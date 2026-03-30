const mongoose = require('mongoose');

const taskSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  title: { type: String, required: true },
  description: { type: String },
  scheduledTime: { type: Date, required: true },
  category: { type: String, enum: ['medicine', 'meal', 'exercise', 'checkup', 'other'], default: 'medicine' },
  status: { type: String, enum: ['pending', 'completed', 'missed'], default: 'pending' },
  completedAt: { type: Date }
}, { timestamps: true });

module.exports = mongoose.model('Task', taskSchema);
