const mongoose = require('mongoose');

/**
 * Database connection logic with robust error handling for local development.
 * If local connection fails, it provides specific troubleshooting steps.
 */
const connectDB = async () => {
  const mongoUri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/memora_dev';

  try {
    console.log(`📡 Connecting to MongoDB... [URI: ${mongoUri}]`);
    
    await mongoose.connect(mongoUri, {
      serverSelectionTimeoutMS: 5000, // Wait only 5 seconds before failing
    });
    
    console.log(`✅ MongoDB Connected: ${mongoose.connection.host}`);
  } catch (err) {
    console.error(`❌ DATABASE CONNECTION FAILED: ${err.message}`);
    
    if (mongoUri.includes('127.0.0.1') || mongoUri.includes('localhost')) {
      console.log('\n---------------------------------------------------------');
      console.log(' 👉 TROUBLESHOOTING LOCAL MONGODB ERROR');
      console.log(' 1. Ensure MongoDB is installed on your machine.');
      console.log(' 2. Check if the "MongoDB" service is currently RUNNING.');
      console.log('    - Windows: Run "services.msc" and start "MongoDB Server".');
      console.log('    - Or run: "net start MongoDB" in an Admin terminal.');
      console.log('---------------------------------------------------------');
      console.log(' 💡 TIP: You can also use a free MongoDB Atlas cloud URI.');
      console.log('    Update the MONGO_URI in your .env file to use Atlas.');
      console.log('---------------------------------------------------------\n');
    }
    
    process.exit(1);
  }
};

module.exports = connectDB;


