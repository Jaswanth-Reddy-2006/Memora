const mongoose = require('mongoose');

const moodLogSchema = new mongoose.Schema({
  patientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  value: { type: Number, required: true, min: 1, max: 10 }, // 1 (Distressed) to 10 (Joyful)
  label: { type: String, default: 'neutral' }, // calm, anxious, confused, happy, sad
  trigger: { type: String, default: '' }, // What caused the mood change
  notes: { type: String, default: '' },
  capturedAt: { type: Date, default: Date.now }
}, { timestamps: true });

module.exports = mongoose.model('MoodLog', moodLogSchema);
