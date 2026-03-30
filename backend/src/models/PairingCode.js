const mongoose = require('mongoose');

const pairingCodeSchema = new mongoose.Schema({
  code: { type: String, required: true, unique: true },
  caregiverId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  used: { type: Boolean, default: false },
  expiresAt: { type: Date, required: true },
}, { timestamps: true });

// Automatic cleanup: MongoDB TTL index removes expired docs after 1 hour
pairingCodeSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 3600 });

module.exports = mongoose.model('PairingCode', pairingCodeSchema);
