const MoodLog = require('../models/MoodLog');
const Task = require('../models/Task');
const Alert = require('../models/Alert');
const User = require('../models/User');

exports.getDailyRecap = async (req, res) => {
  try {
    const userId = req.user._id;
    const userRole = req.user.role;

    let patientId;
    if (userRole === 'patient') {
      patientId = userId;
    } else {
      const user = await User.findById(userId);
      patientId = user.linkedPatientId;
    }

    if (!patientId) {
      return res.status(400).json({ message: 'No linked patient found' });
    }

    // Capture today's range
    const startOfDay = new Date();
    startOfDay.setHours(0, 0, 0, 0);
    const endOfDay = new Date();
    endOfDay.setHours(23, 59, 59, 999);

    // 1. Fetch Mood Trend
    const moods = await MoodLog.find({
      patientId,
      createdAt: { $gte: startOfDay, $lte: endOfDay }
    });

    // 2. Fetch Task Progress
    const tasks = await Task.find({
      patientId,
      dueDate: { $gte: startOfDay, $lte: endOfDay }
    });

    // 3. Fetch Alerts
    const alerts = await Alert.find({
      patientId,
      createdAt: { $gte: startOfDay, $lte: endOfDay }
    });

    // Aggregation Logic
    const avgMood = moods.length > 0 
      ? moods.reduce((acc, curr) => acc + curr.value, 0) / moods.length 
      : 5;
    
    const completedTasks = tasks.filter(t => t.status === 'completed').length;
    const pendingTasks = tasks.filter(t => t.status === 'pending').length;
    const emergencyAlerts = alerts.filter(a => a.type === 'emergency').length;

    // AI-like Summary (Mock Logic for now)
    let summary = 'The day has been relatively stable.';
    if (emergencyAlerts > 0) summary = 'System detected a fallback or safety concern earlier.';
    else if (avgMood < 4) summary = 'Patient showed signs of increased anxiety today.';
    else if (completedTasks === tasks.length && tasks.length > 0) summary = 'Productive day! Patient completed all medications and tasks.';

    res.json({
      date: new Date(),
      summary,
      stats: {
        avgMood: avgMood.toFixed(1),
        tasksCompleted: completedTasks,
        tasksTotal: tasks.length,
        criticalAlerts: emergencyAlerts
      }
    });

  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
