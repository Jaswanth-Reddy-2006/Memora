const axios = require('axios');
const io = require('socket.io-client');

const API_URL = 'http://localhost:5000/api';
const SOCKET_URL = 'http://localhost:5000';

let authToken = '';
let userId = '';
let socket;

const log = (msg) => console.log(`[SIM] ${new Date().toLocaleTimeString()} - ${msg}`);

async function setup() {
  log('Starting Simulation Setup...');
  try {
    // 1. Login as a test patient (Assuming seed.js has run or using default)
    const loginRes = await axios.post(`${API_URL}/auth/login`, {
      email: 'patient@test.com',
      password: 'password123'
    });

    
    authToken = loginRes.data.token;
    userId = loginRes.data._id;
    log(`Logged in as User: ${userId}`);

    // 2. Connect Socket
    socket = io(SOCKET_URL);
    socket.on('connect', () => {
      log('Socket connected. Joining room...');
      socket.emit('join', userId);
    });

    socket.on('new_alert', (alert) => {
      log(`🔔 ALERT RECEIVED: [${alert.type.toUpperCase()}] ${alert.title}`);
      log(`   Description: ${alert.description}`);
    });

    socket.on('location_update', (loc) => {
      log(`📍 Location Updated: ${loc.lat}, ${loc.lng}`);
    });

  } catch (err) {
    console.error('Setup failed:', err.message);
    process.exit(1);
  }
}

async function testMissedTask() {
  log('\n--- 🧪 TEST: Missed Task Detection ---');
  // Create a task that was scheduled 5 minutes ago
  const taskRes = await axios.post(`${API_URL}/tasks`, {
    title: 'Simulated Medicine',
    time: '12:00 PM', // Human readable for now, backend might parse
    scheduledTime: new Date(Date.now() - 5 * 60 * 1000), // 5 mins ago
    category: 'medicine'
  }, { headers: { Authorization: `Bearer ${authToken}` } });

  log(`Task created (scheduled for 5 mins ago): ${taskRes.data._id}`);
  
  // Trigger monitor manually
  log('Triggering monitor...');
  await axios.post(`${API_URL}/sim/trigger-monitor`, { type: 'missed_tasks' });
  
  // Wait for socket alert
  log('Waiting for alert broadcast...');
}

async function testGeofencing() {
  log('\n--- 🧪 TEST: Geofencing Breach ---');
  // Home is 12.9716, 77.5946 (Default from SessionProvider)
  log('Injecting movement out of safe zone (800m)...');
  await axios.post(`${API_URL}/activity/location`, {
    lat: 13.0, // Significant offset
    lng: 78.0
  }, { headers: { Authorization: `Bearer ${authToken}` } });
}

async function testAIFallback() {
  log('\n--- 🧪 TEST: AI Service Fallback ---');
  log('Requesting risk assessment with AI Service simulated as "OFFLINE"...');
  // Note: This relies on the backend actual logic trying and failing to reach AI_SERVICE_URL
  const riskRes = await axios.get(`${API_URL}/activity/risk/${userId}`, {
    headers: { Authorization: `Bearer ${authToken}` }
  });
  
  log(`Risk Status: ${riskRes.data.status}`);
  log(`Reason: ${riskRes.data.reason}`);
  if (riskRes.data.reason.includes('Fallback')) {
    log('✅ Fallback Logic Verified!');
  }
}

async function runSimulation() {
  await setup();
  
  await testAIFallback();
  await testGeofencing();
  await testMissedTask();

  log('\nSimulation complete. Keeping process alive for 5s to capture late alerts...');
  setTimeout(() => {
    socket.disconnect();
    process.exit(0);
  }, 5000);
}

runSimulation();
