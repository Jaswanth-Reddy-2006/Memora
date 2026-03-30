const express = require('express');
const router = express.Router();
const { triggerMonitor } = require('../controllers/simController');

// Manual monitor triggers for simulation/testing
router.post('/trigger-monitor', triggerMonitor);

module.exports = router;
