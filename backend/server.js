require('dotenv').config();
const express = require('express');
const http = require('http');
const socketIo = require('socket.io');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const mongoSanitize = require('mongo-sanitize');
const morgan = require('morgan');
const connectDB = require('./src/config/db');


// Connect to database
connectDB().catch(err => {
  console.error('❌ Mongoose initial connection error:', err);
});

// Global Error Handling to prevent silent crashes
process.on('uncaughtException', (err) => {
  console.error('🔥 UNCAUGHT EXCEPTION! Shutting down...', err.name, err.message);
  console.error(err.stack);
  process.exit(1);
});

process.on('unhandledRejection', (err) => {
  console.error('🔥 UNHANDLED REJECTION! Shutting down...', err.name, err.message);
  console.error(err.stack);
  process.exit(1);
});

const app = express();

// 1. Rate Limiting (Disabled for Testing Phase)
/*
const globalLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100
});

app.use('/api/', globalLimiter);
*/


const server = http.createServer(app);
const io = socketIo(server, {
  cors: {
    origin: process.env.ALLOWED_ORIGINS ? process.env.ALLOWED_ORIGINS.split(',') : "*",
    methods: ["GET", "POST"]
  }
});

// Security Middleware
app.use(helmet());
app.use(cors({
  origin: "*",
  methods: ["GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"],
  allowedHeaders: ["Content-Type", "Authorization"]
}));
app.use(express.json());
app.use(morgan('dev')); // Cleaner dev logging

// Prevent NoSQL Injection
app.use((req, res, next) => {
  req.body = mongoSanitize(req.body);
  req.query = mongoSanitize(req.query);
  req.params = mongoSanitize(req.params);
  next();
});

// Make io accessible to our routers
app.set('io', io);

// Routes
app.use('/api/auth', require('./src/routes/authRoutes'));

app.use('/api/tasks', require('./src/routes/taskRoutes'));
app.use('/api/alerts', require('./src/routes/alertRoutes'));
app.use('/api/activity', require('./src/routes/activityRoutes'));
app.use('/api/sim', require('./src/routes/simRoutes'));
app.use('/api/persons', require('./src/routes/personRoutes'));
app.use('/api/pairing', require('./src/routes/pairingRoutes'));
app.use('/api/profile', require('./src/routes/profileRoutes'));
app.use('/api/memories', require('./src/routes/memoryRoutes'));
app.use('/api/recap', require('./src/routes/recapRoutes'));


// Socket.IO Connection Logic
io.on('connection', (socket) => {
  console.log('New client connected');
  
  socket.on('join', (userId) => {
    socket.join(userId);
    console.log(`User ${userId} joined room`);
  });

  socket.on('disconnect', () => {
    console.log('Client disconnected');
  });
});

// Start Background Monitoring
const { startMonitor } = require('./src/services/monitorService');
startMonitor(io);

app.get('/', (req, res) => res.send('Memora API is running'));

app.get('/api/health', (req, res) => {
  res.json({
    status: 'UP',
    database: mongoose.connection.readyState === 1 ? 'Connected' : 'Disconnected',
    mode: process.env.NODE_ENV || 'development',
    time: new Date().toISOString()
  });
});

const PORT = process.env.PORT || 5000;

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running in ${process.env.NODE_ENV || 'development'} mode on port ${PORT}`);
  console.log(`📡 Reachable via: http://localhost:${PORT} or http://10.0.2.2:${PORT} (Android Emulator)`);
});

