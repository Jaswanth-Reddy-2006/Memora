const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/authMiddleware');
const { generateCode, redeemCode, linkStatus } = require('../controllers/pairingController');

router.post('/generate', protect, generateCode);
router.post('/redeem', protect, redeemCode);
router.get('/status', protect, linkStatus);

module.exports = router;
