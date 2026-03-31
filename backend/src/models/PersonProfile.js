const mongoose = require('mongoose');

const personProfileSchema = new mongoose.Schema({
  name: { type: String, required: true, trim: true },
  relationship: { 
    type: String, 
    required: true,
    enum: ['son', 'daughter', 'spouse', 'sibling', 'doctor', 'nurse', 'friend', 'neighbor', 'other']
  },
  notes: { type: String, default: '' },
  photoData: { type: String, default: '' }, // Base64 encoded image
  faceEmbedding: { type: [Number], default: [] }, // Face feature vector
  importanceLevel: { type: Number, default: 3, min: 1, max: 5 },
  lastSeen: { type: Date, default: null },
  interactionCount: { type: Number, default: 0 },
  isWarning: { type: Boolean, default: false }, // If true, triggers a caution alert for patient
  isVerified: { type: Boolean, default: true }, // Verified by caregiver
  patientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  addedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
}, { timestamps: true });

// Index for fast patient lookups
personProfileSchema.index({ patientId: 1 });

module.exports = mongoose.model('PersonProfile', personProfileSchema);
