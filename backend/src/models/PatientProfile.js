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
}, { timestamps: true });

module.exports = mongoose.model('PatientProfile', patientProfileSchema);
