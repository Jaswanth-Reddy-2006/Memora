const jwt = require('jsonwebtoken');
const User = require('../models/User');

const protect = async (req, res, next) => {
  let token;
  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    try {
      token = req.headers.authorization.split(' ')[1];
      const decoded = jwt.verify(token, process.env.JWT_SECRET || 'memora_super_secret_dev_key');
      const user = await User.findById(decoded.id).select('-password');
      
      if (!user || user.tokenVersion !== decoded.version) {
        return res.status(401).json({ message: 'Session expired or invalidated' });
      }
      
      req.user = user;
      return next();
    } catch (error) {

      console.error(error);
      return res.status(401).json({ message: 'Not authorized, token failed' });
    }
  }

  if (!token) {
    return res.status(401).json({ message: 'Not authorized, no token' });
  }
};


module.exports = { protect };
