const express = require('express');
const router = express.Router();
const { check, validationResult } = require('express-validator');
const { registerUser, loginUser, refreshTokens, updateSafeZone } = require('../controllers/authController');


const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }
  next();
};

const { protect } = require('../middleware/authMiddleware');
const rateLimit = require('express-rate-limit');

/*
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, 
  max: 5,
  message: { message: 'Too many login attempts, please try again in 15 minutes.' }
});
*/
const authLimiter = (req, res, next) => next(); // Bypass for testing

const { 
  userRegisterSchema, 
  loginSchema, 
  validateRequest 
} = require('../middleware/validationSchema');

router.post('/register', validateRequest(userRegisterSchema), registerUser);
router.post('/login', authLimiter, validateRequest(loginSchema), loginUser);



router.post('/refresh', refreshTokens);

router.put('/safezone', protect, updateSafeZone);

module.exports = router;


