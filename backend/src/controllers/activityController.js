const ActivityLog = require('../models/ActivityLog');
const Task = require('../models/Task');
const User = require('../models/User');
const axios = require('axios');

const AI_SERVICE_URL = process.env.AI_SERVICE_URL || 'http://localhost:8000';

// @route   POST /api/activity/update
const updateActivity = async (req, res) => {
  try {
    const { action } = req.body;
    
    let log = await ActivityLog.findOne({ userId: req.user._id });
    
    if (log) {
      log.lastActive = Date.now();
      log.action = action || log.action;
      await log.save();
    } else {
      log = await ActivityLog.create({
        userId: req.user._id,
        lastActive: Date.now(),
        action: action || 'Logged in'
      });
    }

    res.json(log);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   GET /api/activity/risk/:userId
const getRiskAssessment = async (req, res) => {
  try {
    const userId = req.params.userId;
    const taskHistory = await Task.find({ userId }).sort({ createdAt: -1 }).limit(10);
    const activityLog = await ActivityLog.findOne({ userId });

    const inactivityMinutes = activityLog 
      ? Math.floor((Date.now() - new Date(activityLog.lastActive)) / 60000)
      : 1440; // Default to 1 day if no log

    try {
      const response = await axios.post(`${AI_SERVICE_URL}/predict-risk`, {
        userId,
        // Limit history size to prevent payload attacks
        taskHistory: taskHistory.slice(0, 50).map(t => ({ title: t.title, status: t.status })),
        inactivityMinutes
      }, {
        headers: {
          'X-API-KEY': process.env.AI_SERVICE_API_KEY || 'memora_internal_ai_secret_dev'
        }
      });
      res.json(response.data);
    } catch (aiError) {

      console.warn('AI Service Down. Falling back to Rule-based system.');
      
      // Fallback Logic
      const missedTasksCount = taskHistory.filter(t => t.status === 'missed').length;
      let riskScore = 0.1; // Baseline
      let status = 'Low';
      let reason = 'Normal activity detected.';

      if (missedTasksCount >= 3 || inactivityMinutes > 120) {
        riskScore = 0.85;
        status = 'High';
        reason = 'Critical: Multiple missed tasks and prolonged inactivity detected.';
      } else if (missedTasksCount >= 1 || inactivityMinutes > 60) {
        riskScore = 0.45;
        status = 'Medium';
        reason = 'Warning: Inactivity or missed tasks noted.';
      }

      res.json({
        userId,
        riskScore,
        status,
        reason: `${reason} (Rule-based Fallback)`
      });
    }
  } catch (error) {
    console.error('Risk Assessment Error:', error.message);
    res.status(500).json({ message: error.message });
  }
};

// @route   POST /api/activity/location
const updateLocation = async (req, res) => {
  try {
    const { lat, lng } = req.body;
    const user = await User.findById(req.user._id);

    if (user) {
      user.lastLocation = {
        lat,
        lng,
        updatedAt: Date.now()
      };
      await user.save();
      
      // Emit real-time location update (for caregiver map)
      const io = req.app.get('io');
      io.to(user._id.toString()).emit('location_update', user.lastLocation);

      res.json(user.lastLocation);
    } else {
      res.status(404).json({ message: 'User not found' });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = { updateActivity, getRiskAssessment, updateLocation };



