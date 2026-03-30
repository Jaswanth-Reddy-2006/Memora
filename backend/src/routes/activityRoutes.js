const express = require('express');
const router = express.Router();
const { updateActivity, getRiskAssessment, updateLocation } = require('../controllers/activityController');
const { protect } = require('../middleware/authMiddleware');


const { locationSchema, validateRequest } = require('../middleware/validationSchema');


router.route('/update')
  .post(protect, updateActivity);

router.route('/location')
  .post(protect, validateRequest(locationSchema), updateLocation);

router.route('/risk/:userId')
  .get(protect, getRiskAssessment);




module.exports = router;
