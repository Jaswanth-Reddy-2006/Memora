const express = require('express');
const router = express.Router();
const { getAlerts, createAlert, dismissAlert } = require('../controllers/alertController');
const { alertSchema, validateRequest } = require('../middleware/validationSchema');
const { protect } = require('../middleware/authMiddleware');

router.route('/')
  .get(protect, getAlerts)
  .post(protect, validateRequest(alertSchema), createAlert);

router.route('/:id/dismiss')
  .patch(protect, dismissAlert);

module.exports = router;
