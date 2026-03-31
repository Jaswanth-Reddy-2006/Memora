const Memory = require('../models/Memory');
const User = require('../models/User');

exports.getMemories = async (req, res) => {
  try {
    const userId = req.user._id;
    const userRole = req.user.role;

    let patientId;
    if (userRole === 'patient') {
      patientId = userId;
    } else {
      // For caregiver, use the linked patient
      const user = await User.findById(userId);
      patientId = user.linkedPatientId;
    }

    if (!patientId) {
      return res.status(400).json({ message: 'No linked patient found' });
    }

    const memories = await Memory.find({ patientId }).sort({ dateOccurred: -1 });
    res.json(memories);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.createMemory = async (req, res) => {
  try {
    const { imageUrl, description, narrativeText, dateOccurred, emotionalImpact, isFavorite } = req.body;
    
    // Only caregiver should create memories initially
    if (req.user.role !== 'caregiver') {
      return res.status(403).json({ message: 'Only caregivers can add memories' });
    }

    const caregiver = await User.findById(req.user._id);
    if (!caregiver.linkedPatientId) {
      return res.status(400).json({ message: 'No linked patient found' });
    }

    const newMemory = new Memory({
      patientId: caregiver.linkedPatientId,
      caregiverId: req.user._id,
      imageUrl,
      description,
      narrativeText,
      dateOccurred: dateOccurred || Date.now(),
      emotionalImpact: emotionalImpact || 'soothing',
      isFavorite: isFavorite || false
    });

    const savedMemory = await newMemory.save();
    res.status(201).json(savedMemory);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.incrementView = async (req, res) => {
  try {
    const memory = await Memory.findByIdAndUpdate(
      req.params.id,
      { $inc: { viewCount: 1 } },
      { new: true }
    );
    res.json(memory);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
