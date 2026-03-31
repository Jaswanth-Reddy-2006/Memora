const User = require('../models/User');
const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'memora_super_secret_dev_key';

const generateAccessToken = (user) => {
  return jwt.sign({ id: user._id, version: user.tokenVersion }, JWT_SECRET, { expiresIn: '1h' });
};

const generateRefreshToken = async (user) => {
  const token = jwt.sign({ id: user._id, version: user.tokenVersion }, JWT_SECRET, { expiresIn: '7d' });
  const expiresAt = new Date();
  expiresAt.setDate(expiresAt.getDate() + 7);
  
  // Explicit instantiation and save to ensure atomic consistency for reuse detection
  const dbUser = await User.findById(user._id);
  dbUser.refreshToken = {
    token: token,
    expiresAt: expiresAt,
    lastUsedAt: Date.now()
  };
  await dbUser.save();
  
  return token;
};




// @route   POST /api/auth/register
const registerUser = async (req, res) => {
  try {
    const { name, email, password, role } = req.body;
    
    if (!name || !email || !password || !role) {
      return res.status(400).json({ message: 'Please provide all fields' });
    }

    const userExists = await User.findOne({ email });
    if (userExists) {
      return res.status(400).json({ message: 'User already exists' });
    }

    const user = await User.create({ name, email, password, role });
    
    if (user) {
      const token = generateAccessToken(user);
      const refreshToken = await generateRefreshToken(user);

      res.status(201).json({
        _id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        token,
        refreshToken
      });
    } else {
      res.status(400).json({ message: 'Invalid user data' });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   POST /api/auth/login
const loginUser = async (req, res) => {
  try {
    const { email, password } = req.body;
    
    const user = await User.findOne({ email });

    if (user && (await user.matchPassword(password))) {
      // RESET tokenVersion on fresh login to invalidate old potentially lingering sessions
      user.tokenVersion += 1;
      await user.save();

      const token = generateAccessToken(user);
      const refreshToken = await generateRefreshToken(user);

      res.json({
        _id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        linkedPatientId: user.linkedPatientId,
        linkedCaregiverId: user.linkedCaregiverId,
        emergencyContacts: user.emergencyContacts || [],
        safeZone: user.safeZone || { radius: 500 },
        token,
        refreshToken
      });

    } else {
      res.status(401).json({ message: 'Invalid email or password' });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   POST /api/auth/refresh
const refreshTokens = async (req, res) => {
  try {
    const { refreshToken } = req.body;
    if (!refreshToken) return res.status(400).json({ message: 'No refresh token provided' });

    let decoded;
    try {
      decoded = jwt.verify(refreshToken, JWT_SECRET);
    } catch (err) {
      return res.status(401).json({ message: 'Token integrity check failed' });
    }

    // Force fetch fresh user from DB to avoid any stale memory state
    const user = await User.findById(decoded.id);
    if (!user) {
      return res.status(401).json({ message: 'User not found' });
    }

    // 1. Version Check
    if (decoded.version !== user.tokenVersion) {
      console.log(`[AUTH] Version mismatch: token=${decoded.version}, db=${user.tokenVersion}`);
      return res.status(401).json({ message: 'Session expired or invalidated' });
    }

    // 2. Reuse Detection
    if (user.refreshToken.token !== refreshToken) {
      console.error(`⚠️  SECURITY ALERT: Refresh token reuse detected for User ${user._id}!`);
      console.error(`   Incoming: ${refreshToken.substring(0, 20)}...`);
      console.error(`   DB:       ${user.refreshToken.token?.substring(0, 20)}...`);
      
      user.tokenVersion += 1; // Invalidate ALL current tokens
      user.refreshToken = undefined;
      await user.save();
      return res.status(403).json({ message: 'Security alert: Token reuse detected. Please login again.' });
    }


    // 3. Expiration Check
    if (user.refreshToken.expiresAt < new Date()) {
      return res.status(401).json({ message: 'Refresh token expired' });
    }

    // Success: Generate new pair and rotate
    const newToken = generateAccessToken(user);
    const newRefreshToken = await generateRefreshToken(user);

    res.json({
      token: newToken,
      refreshToken: newRefreshToken
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};


// @route   PUT /api/auth/safezone
const updateSafeZone = async (req, res) => {
  try {
    const { lat, lng, radius } = req.body;
    const user = await User.findById(req.user._id);

    if (user) {
      user.safeZone = {
        lat: lat ?? user.safeZone.lat,
        lng: lng ?? user.safeZone.lng,
        radius: radius ?? user.safeZone.radius
      };
      await user.save();
      res.json(user.safeZone);
    } else {
      res.status(404).json({ message: 'User not found' });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = { registerUser, loginUser, refreshTokens, updateSafeZone };


