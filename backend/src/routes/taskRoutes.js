const express = require('express');
const router = express.Router();
const { getTasks, createTask, updateTaskStatus } = require('../controllers/taskController');
const { taskSchema, validateRequest } = require('../middleware/validationSchema');
const { protect } = require('../middleware/authMiddleware');

router.route('/')
  .get(protect, getTasks)
  .post(protect, validateRequest(taskSchema), createTask);


router.route('/:id')
  .patch(protect, updateTaskStatus);

module.exports = router;
