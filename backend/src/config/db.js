const mongoose = require('mongoose');

/**
 * Database connection logic with robust error handling for local development.
 * If local connection fails, it provides specific troubleshooting steps.
 */
const connectDB = async () => {
  let mongoUri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/memora_dev';

  // Fallback to Memory Server if specified or if Atlas fails
  const useMemoryServer = process.env.NODE_ENV === 'development' && (mongoUri === 'memory' || process.env.USE_MEMORY_DB === 'true');

  if (useMemoryServer) {
    try {
      const { MongoMemoryServer } = require('mongodb-memory-server');
      const mongod = await MongoMemoryServer.create();
      mongoUri = mongod.getUri();
      console.log('🧠 Using In-Memory MongoDB for development');
    } catch (err) {
      console.error('❌ Failed to start MongoDB Memory Server:', err.message);
    }
  }

  try {
    console.log(`📡 Connecting to MongoDB... [URI: ${mongoUri}]`);
    
    await mongoose.connect(mongoUri, {
      serverSelectionTimeoutMS: 5000,
    });
    
    console.log(`✅ MongoDB Connected: ${mongoose.connection.host}`);

    // Auto-seed in development for "Zero Issue" setup
    const autoSeed = require('../utils/autoSeed');
    await autoSeed();
  } catch (err) {
    console.error(`❌ DATABASE CONNECTION FAILED: ${err.message}`);
    
    if (process.env.NODE_ENV === 'development' && !useMemoryServer) {
      console.log('💡 TIP: You can use "MONGO_URI=memory" in your .env to use an in-memory database.');
    }
    
    process.exit(1);
  }

};

module.exports = connectDB;


