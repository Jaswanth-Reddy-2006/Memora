require('dotenv').config();
const mongoose = require('mongoose');
const User = require('./src/models/User');
const Task = require('./src/models/Task');
const Alert = require('./src/models/Alert');
const ActivityLog = require('./src/models/ActivityLog');
const connectDB = require('./src/config/db');

const seedData = async () => {
  try {
    await connectDB();
    
    // Clear existing
    await User.deleteMany();
    await Task.deleteMany();
    await Alert.deleteMany();
    await ActivityLog.deleteMany();

    // Create users
    const patientUrl = await User.create({
      name: 'Rajesh Kumar',
      email: 'patient@test.com', // Match default tests
      password: 'password123',
      role: 'patient'
    });
    
    const caregiver = await User.create({
      name: 'Anjali Sharma',
      email: 'caregiver@test.com',
      password: 'password123',
      role: 'caregiver'
    });

    // Create Tasks
    const today = new Date();
    await Task.create([
      {
        userId: patientUrl._id,
        title: 'Metformin 500mg',
        description: 'Take after breakfast',
        scheduledTime: new Date(today.getFullYear(), today.getMonth(), today.getDate(), 8, 0, 0),
        category: 'medicine'
      },
      {
        userId: patientUrl._id,
        title: 'Morning Walk',
        description: '20-minute gentle walk',
        scheduledTime: new Date(today.getFullYear(), today.getMonth(), today.getDate(), 9, 30, 0),
        category: 'exercise'
      }
    ]);

    // Create Activity
    await ActivityLog.create({
      userId: patientUrl._id,
      lastActive: Date.now(),
      action: 'woke up'
    });

    console.log('Seed data imported!');
    process.exit();
  } catch (error) {
    console.error(error);
    process.exit(1);
  }
};

seedData();
