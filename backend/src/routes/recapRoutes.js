const express = require('express');
const router = express.Router();
const recapController = require('../controllers/recapController');
const { protect } = require('../middleware/authMiddleware');

router.use(protect);

router.get('/daily', recapController.getDailyRecap);

module.exports = router;
