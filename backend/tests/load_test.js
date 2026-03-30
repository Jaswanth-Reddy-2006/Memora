const axios = require('axios');
const io = require('socket.io-client');

const API_URL = 'http://localhost:5000/api';
const SOCKET_URL = 'http://localhost:5000';
const NUM_USERS = 10;

async function simulateUser(index) {
  const email = `user${index}@test.com`;
  const name = `Stress User ${index}`;
  
  try {
    // 1. Register/Login
    let token, userId;
    try {
        const loginRes = await axios.post(`${API_URL}/auth/login`, {
            email: 'patient@test.com', // Use existing for simplicity in this mock
            password: 'password123'
        });
        token = loginRes.data.token;
        userId = loginRes.data._id;
    } catch (e) {
        console.error(`User ${index} login failed`);
        return;
    }

    // 2. Connect Socket
    const socket = io(SOCKET_URL);
    socket.emit('join', userId);

    let alertCount = 0;
    socket.on('new_alert', () => {
      alertCount++;
    });

    // 3. Spam Location Updates (Stress Test)
    for (let i = 0; i < 5; i++) {
        await axios.post(`${API_URL}/activity/location`, {
            lat: 12.9716 + (Math.random() * 0.1),
            lng: 77.5946 + (Math.random() * 0.1)
        }, { headers: { Authorization: `Bearer ${token}` } });
        
        await new Promise(r => setTimeout(r, 100)); // 100ms interval
    }

    console.log(`✅ User ${index} finished stress actions. Received ${alertCount} alerts.`);
    socket.disconnect();
  } catch (err) {
    console.error(`❌ User ${index} error:`, err.message);
  }
}

async function runLoadTest() {
  console.log(`🚀 Starting Load Test with ${NUM_USERS} concurrent simulations...`);
  const startTime = Date.now();
  
  const users = [];
  for (let i = 0; i < NUM_USERS; i++) {
    users.push(simulateUser(i));
  }

  await Promise.all(users);
  
  const duration = (Date.now() - startTime) / 1000;
  console.log(`\n🏁 Load Test Finished in ${duration}s`);
}

runLoadTest();
