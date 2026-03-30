const mongoose = require('mongoose');

const activityLogSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  lastActive: { type: Date, default: Date.now },
  action: { type: String } // e.g. "Completed morning walk"
}, { timestamps: true });

module.exports = mongoose.model('ActivityLog', activityLogSchema);
