const cron = require('node-cron');
const Task = require('../models/Task');
const Alert = require('../models/Alert');
const ActivityLog = require('../models/ActivityLog');

const checkMissedTasks = async (io) => {
  const now = new Date();
  try {
    const missedTasks = await Task.find({
      status: 'pending',
      scheduledTime: { $lt: now }
    }).populate('userId');

    for (const task of missedTasks) {
      task.status = 'missed';
      await task.save();

      const alert = await Alert.create({
        userId: task.userId._id,
        title: 'Missed Medication',
        description: `Scheduled dose of ${task.title} was missed at ${task.scheduledTime.toLocaleTimeString()}.`,
        type: task.category === 'medicine' ? 'missed_medicine' : 'missed_task',
        severity: 'high'
      });

      // Broadcast to user room (Caregiver & Patient)
      io.to(task.userId._id.toString()).emit('new_alert', alert);
      io.to(task.userId._id.toString()).emit('task_update', task);
    }
  } catch (error) {
    console.error('Error checking missed tasks:', error);
  }
};

const checkInactivity = async (io) => {
  const tenMinutesAgo = new Date(Date.now() - 10 * 60 * 1000);
  try {
    // Find activity logs that haven't been updated in 10 minutes
    const inactiveLogs = await ActivityLog.find({
      lastActive: { $lt: tenMinutesAgo }
    }).populate('userId');

    for (const log of inactiveLogs) {
      // Check if we already have an active inactivity alert for this user
      const existingAlert = await Alert.findOne({
        userId: log.userId._id,
        type: 'inactivity',
        status: 'active'
      });

      if (!existingAlert) {
        const alert = await Alert.create({
          userId: log.userId._id,
          title: 'Inactivity Detected',
          description: `No activity detected from ${log.userId.name} for over 10 minutes.`,
          type: 'inactivity',
          severity: 'medium'
        });
        io.to(log.userId._id.toString()).emit('new_alert', alert);
      }
    }
  } catch (error) {
    console.error('Error checking inactivity:', error);
  }
};

const checkAnomalies = async (io) => {
  try {
    const users = await Task.distinct('userId');
    const twentyFourHoursAgo = new Date(Date.now() - 24 * 60 * 1000 * 60);

    for (const userId of users) {
      const missedCount = await Task.countDocuments({
        userId,
        status: 'missed',
        updatedAt: { $gt: twentyFourHoursAgo }
      });

      if (missedCount >= 3) {
        const existingAlert = await Alert.findOne({
          userId,
          type: 'general',
          title: 'Unusual Patterns Detected',
          status: 'active'
        });

        if (!existingAlert) {
          const alert = await Alert.create({
            userId,
            title: 'Unusual Patterns Detected',
            description: `Patient has missed ${missedCount} tasks in the last 24 hours. Consider a wellness check.`,
            type: 'general',
            severity: 'high'
          });
          io.to(userId.toString()).emit('new_alert', alert);
        }
      }
    }
  } catch (error) {
    console.error('Error checking anomalies:', error);
  }
};

const startMonitor = (io) => {
  console.log('Intelligent monitoring service started...');
  // Run every minute
  cron.schedule('* * * * *', () => {
    checkMissedTasks(io);
    checkInactivity(io);
    checkAnomalies(io);
  });
};


module.exports = { 
  startMonitor, 
  checkMissedTasks, 
  checkInactivity, 
  checkAnomalies 
};

