const User = require('../models/User');

/**
 * Automatically seeds the database with test users if the collection is empty.
 * This ensures the "Login Credentials" work instantly in development.
 */
const autoSeed = async () => {
  if (process.env.NODE_ENV !== 'development') return;

  try {
    const userCount = await User.countDocuments();
    if (userCount === 0) {
      console.log('🌱 No users found. Auto-seeding test accounts...');
      
      await User.create([
        {
          name: 'Rajesh Kumar',
          email: 'patient@test.com',
          password: 'password123',
          role: 'patient'
        },
        {
          name: 'Anjali Sharma',
          email: 'caregiver@test.com',
          password: 'password123',
          role: 'caregiver'
        }
      ]);
      
      console.log('✅ Auto-seed complete. Test accounts ready!');
    }
  } catch (err) {
    if (err.name === 'MongoServerError' && err.code === 11000) {
      console.log('🌱 Auto-seed: Test accounts already exist.');
    } else {
      console.error('❌ Auto-seed failed:', err.message);
    }
  }
};

module.exports = autoSeed;
