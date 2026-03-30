const Alert = require('../models/Alert');

// @route   GET /api/alerts
const getAlerts = async (req, res) => {
  try {
    // Caregivers get alerts for their associated patient. 
    // MVP: Caregiver sees all alerts for now, or match by userId if linked.
    const alerts = await Alert.find({ status: 'active' }).sort({ timestamp: -1 });
    res.json(alerts);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   POST /api/alerts
const createAlert = async (req, res) => {
  try {
    const { title, description, type, severity } = req.body;
    const io = req.app.get('io');
    
    const alert = new Alert({
      userId: req.user._id, // the patient triggering it
      title,
      description,
      type,
      severity
    });

    const createdAlert = await alert.save();
    
    // Broadcast to the user's room
    io.to(req.user._id.toString()).emit('new_alert', createdAlert);
    
    res.status(201).json(createdAlert);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   PATCH /api/alerts/:id/dismiss
const dismissAlert = async (req, res) => {
  try {
    const alert = await Alert.findById(req.params.id);

    if (alert) {
      alert.status = 'dismissed';
      const updatedAlert = await alert.save();
      res.json(updatedAlert);
    } else {
      res.status(404).json({ message: 'Alert not found' });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = { getAlerts, createAlert, dismissAlert };
