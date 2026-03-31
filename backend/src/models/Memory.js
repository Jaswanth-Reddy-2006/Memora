const mongoose = require('mongoose');

const memorySchema = new mongoose.Schema({
  patientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  caregiverId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  imageUrl: { type: String, required: true },
  description: { type: String, default: '' },
  narrativeText: { type: String, default: '' }, // AI/Caregiver story
  dateOccurred: { type: Date, default: Date.now },
  emotionalImpact: { 
    type: String, 
    enum: ['soothing', 'exciting', 'neutral'], 
    default: 'soothing' 
  },
  isFavorite: { type: Boolean, default: false },
  viewCount: { type: Number, default: 0 }
}, { timestamps: true });

module.exports = mongoose.model('Memory', memorySchema);
