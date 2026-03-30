const mongoose = require('mongoose');
const bcrypt = require('bcrypt');

const userSchema = new mongoose.Schema({
  name: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  role: { type: String, enum: ['patient', 'caregiver'], required: true },
  
  // Real-world Intelligence Fields
  safeZone: {
    lat: Number,
    lng: Number,
    radius: { type: Number, default: 500 } // Safe zone radius in meters
  },
  emergencyContacts: [{
    name: String,
    phone: String,
    relationship: String
  }],
  lastLocation: {
    lat: Number,
    lng: Number,
    updatedAt: Date
  },
  
  // Account Linking
  linkedPatientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
  linkedCaregiverId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },

  // Security & Session Fields
  tokenVersion: { type: Number, default: 0 },
  refreshToken: {
    token: String,
    expiresAt: Date,
    lastUsedAt: Date
  }
}, { timestamps: true });





// Password hash middleware
userSchema.pre('save', async function() {
  if (!this.isModified('password')) {
    return;
  }
  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
});


// Match user password
userSchema.methods.matchPassword = async function(enteredPassword) {
  return await bcrypt.compare(enteredPassword, this.password);
};

module.exports = mongoose.model('User', userSchema);
