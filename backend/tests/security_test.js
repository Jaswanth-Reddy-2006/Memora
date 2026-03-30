const axios = require('axios');
const API_URL = 'http://localhost:5000/api';

async function testSecurity() {
  console.log('🛡️ Starting Security Hardening Verification...\n');

  // 1. Test Rate Limiting (Brute Force Protection)
  console.log('[TEST 1] Testing Login Rate Limiting (Max 5 attempts allowed)...');
  for (let i = 1; i <= 6; i++) {
    try {
      await axios.post(`${API_URL}/auth/login`, {
        email: 'attacker@test.com',
        password: 'wrong_password'
      });
    } catch (err) {
      if (err.response?.status === 429) {
        console.log(`✅ Attempt ${i}: Blocked by Rate Limiter (429) - SUCCESS\n`);
        break;
      } else if (i < 6) {
        console.log(`   Attempt ${i}: Rejected with 401 (Wait for 429 on Attempt 6)...`);
      } else {
        console.log(`❌ Attempt ${i}: Expected 429 but got ${err.response?.status} - FAIL`);
      }
    }
  }

  // 2. Test NoSQL Injection Sanitization
  console.log('[TEST 2] Testing NoSQL Injection Sanitization ({ "$gt": "" })...');
  try {
    const res = await axios.post(`${API_URL}/auth/login`, {
      email: { "$gt": "" },
      password: "some_password"
    });
    console.log('❌ Auth accepted NoSQL operator - FAIL\n');
  } catch (err) {
    if (err.response?.status === 400 || err.response?.status === 401) {
      console.log('✅ NoSQL operator sanitized or blocked - SUCCESS\n');
    } else {
      console.log(`❌ Unexpected status for NoSQL test: ${err.response?.status}\n`);
    }
  }

  // 3. Test Token Reuse Detection
  console.log('[TEST 3] Testing Token Reuse Detection...');
  try {
    // a. Login to get a valid pair
    const login = await axios.post(`${API_URL}/auth/login`, {
      email: 'patient@test.com',
      password: 'password123'
    });
    const oldRefreshToken = login.data.refreshToken;
    console.log(`   - Login success. Old token: ${oldRefreshToken.substring(0, 15)}...`);

    // b. Refresh once (valid)
    const refresh1 = await axios.post(`${API_URL}/auth/refresh`, {
      refreshToken: oldRefreshToken
    });
    const newRefreshToken = refresh1.data.refreshToken;
    console.log(`   - First refresh successful. New token: ${newRefreshToken.substring(0, 15)}...`);

    // Small delay to ensure DB consistency in test env
    await new Promise(r => setTimeout(r, 100));

    // c. Attempt to reuse the OLD refresh token
    console.log(`   - Attempting to reuse old token...`);
    const reuseAttempt = await axios.post(`${API_URL}/auth/refresh`, {
      refreshToken: oldRefreshToken
    });
    console.log('❌ Token reuse accepted - FAIL');

  } catch (err) {
    if (err.response?.status === 403 || err.response?.status === 401) {
      console.log(`✅ Token reuse detected and blocked (${err.response?.status}) - SUCCESS\n`);
    } else {
      console.log(`❌ Unexpected status for reuse test: ${err.response?.status}\n`);
    }
  }


  console.log('🏁 Security Verification Complete.');
}

// Make sure the server is running before executing!
testSecurity();
