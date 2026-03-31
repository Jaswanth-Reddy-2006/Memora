const PairingCode = require('../models/PairingCode');
const User = require('../models/User');
const crypto = require('crypto');

// @route   POST /api/pairing/generate
// @desc    Caregiver generates a 6-digit pairing code
const generateCode = async (req, res) => {
  try {
    if (req.user.role !== 'caregiver') {
      return res.status(403).json({ message: 'Only caregivers can generate pairing codes' });
    }

    // Invalidate any existing unused codes for this caregiver
    await PairingCode.updateMany(
      { caregiverId: req.user._id, used: false },
      { used: true }
    );

    // Generate a 6-digit code
    const code = crypto.randomInt(100000, 999999).toString();

    // Set expiration to 10 minutes from now
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000);

    const pairing = await PairingCode.create({
      code,
      caregiverId: req.user._id,
      expiresAt,
    });

    res.status(201).json({
      code: pairing.code,
      expiresAt: pairing.expiresAt,
      expiresInMinutes: 10,
    });
  } catch (error) {
    // Handle duplicate code collision (extremely rare)
    if (error.code === 11000) {
      const code = crypto.randomInt(100000, 999999).toString();
      const expiresAt = new Date(Date.now() + 10 * 60 * 1000);
      const pairing = await PairingCode.create({
        code,
        caregiverId: req.user._id,
        expiresAt,
      });
      return res.status(201).json({
        code: pairing.code,
        expiresAt: pairing.expiresAt,
        expiresInMinutes: 10,
      });
    }
    res.status(500).json({ message: error.message });
  }
};

// @route   POST /api/pairing/redeem
// @desc    Patient enters a code to link with a caregiver
const redeemCode = async (req, res) => {
  try {
    const { code } = req.body;

    if (!code) {
      return res.status(400).json({ message: 'Pairing code is required' });
    }

    if (req.user.role !== 'patient') {
      return res.status(403).json({ message: 'Only patients can redeem pairing codes' });
    }

    const pairing = await PairingCode.findOne({ code, used: false });

    if (!pairing) {
      return res.status(404).json({ message: 'Invalid or expired pairing code' });
    }

    // Check expiration
    if (pairing.expiresAt < new Date()) {
      return res.status(410).json({ message: 'This pairing code has expired' });
    }

    // Link the accounts
    const caregiver = await User.findById(pairing.caregiverId);
    const patient = await User.findById(req.user._id);

    if (!caregiver || !patient) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Bidirectional linking
    caregiver.linkedPatientId = patient._id;
    patient.linkedCaregiverId = caregiver._id;

    await caregiver.save();
    await patient.save();

    // Mark code as used
    pairing.used = true;
    await pairing.save();

    // Notify caregiver via Socket.IO
    if (req.app.get('io')) {
      const io = req.app.get('io');
      io.to(caregiver._id.toString()).emit('pairing_success', {
        patient: { name: patient.name, id: patient._id }
      });
    }

    res.json({
      message: 'Successfully linked!',
      caregiver: { name: caregiver.name, id: caregiver._id },
      patient: { name: patient.name, id: patient._id },
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   GET /api/pairing/status
// @desc    Check if user is linked
const linkStatus = async (req, res) => {
  try {
    const user = await User.findById(req.user._id);
    const linkedId = user.role === 'caregiver' ? user.linkedPatientId : user.linkedCaregiverId;
    
    if (linkedId) {
      const linkedUser = await User.findById(linkedId).select('name role emergencyContacts safeZone');
      res.json({ linked: true, linkedUser });
    } else {
      res.json({ linked: false });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = { generateCode, redeemCode, linkStatus };
