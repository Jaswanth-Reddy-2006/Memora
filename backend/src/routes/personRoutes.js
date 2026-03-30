const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/authMiddleware');
const { addPerson, getPersons, matchPerson, deletePerson } = require('../controllers/personController');

router.post('/', protect, addPerson);
router.get('/:patientId', protect, getPersons);
router.post('/match', protect, matchPerson);
router.delete('/:id', protect, deletePerson);

module.exports = router;
