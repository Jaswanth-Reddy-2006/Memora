const mongoose = require('mongoose');

const patientProfileSchema = new mongoose.Schema({
  patientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true, unique: true },
  caregiverId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  dailyRoutine: { type: String, default: '' },
  medicalConditions: [{ type: String }],
  medicationSchedule: [{ 
    name: String, 
    dosage: String, 
    time: String,
    frequency: { type: String, default: 'daily' }
  }],
  behaviorPatterns: { type: String, default: '' },
  importantPeople: [{ type: String }],
  specialNotes: { type: String, default: '' },
  
  // New Phase 5 Fields
  habits: [{ type: String }], // e.g. "Loves tea at 4pm"
  moodTriggers: [{ type: String }], // e.g. "Loud noises", "Darkness"
  assistantStyle: { 
    type: String, 
    enum: ['comforting', 'cheerful', 'professional'], 
    default: 'comforting' 
  },
  dailyGoals: {
    steps: { type: Number, default: 0 },
    water: { type: Number, default: 0 },
    medsCompleted: { type: Number, default: 0 },
    totalMeds: { type: Number, default: 0 }
  }
}, { timestamps: true });

module.exports = mongoose.model('PatientProfile', patientProfileSchema);
