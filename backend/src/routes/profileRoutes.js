const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/authMiddleware');
const { saveQuestionnaire, getProfile } = require('../controllers/profileController');

router.post('/questionnaire', protect, saveQuestionnaire);
router.get('/:patientId', protect, getProfile);

module.exports = router;
