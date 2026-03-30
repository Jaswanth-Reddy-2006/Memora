const Task = require('../models/Task');

// @route   GET /api/tasks
const getTasks = async (req, res) => {
  try {
    // Should filter by caregroup/patient, for MVP we just get user tasks
    const tasks = await Task.find({ userId: req.user._id });
    res.json(tasks);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   POST /api/tasks
const createTask = async (req, res) => {
  try {
    const { title, description, scheduledTime, category } = req.body;
    const io = req.app.get('io');

    const task = new Task({
      userId: req.user._id,
      title,
      description,
      scheduledTime,
      category,
    });

    const createdTask = await task.save();
    
    // Broadcast for real-time schedule update
    io.to(req.user._id.toString()).emit('new_task', createdTask);
    
    res.status(201).json(createdTask);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   PATCH /api/tasks/:id
const updateTaskStatus = async (req, res) => {
  try {
    const { status } = req.body;
    const io = req.app.get('io');
    const task = await Task.findById(req.params.id);

    if (task) {
      if (task.userId.toString() !== req.user._id.toString()) {
        return res.status(401).json({ message: 'Not authorized' });
      }

      task.status = status;
      if (status === 'completed') {
        task.completedAt = Date.now();
      }
      
      const updatedTask = await task.save();
      
      // Broadcast status change
      io.to(req.user._id.toString()).emit('task_update', updatedTask);
      
      res.json(updatedTask);
    } else {
      res.status(404).json({ message: 'Task not found' });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};


module.exports = { getTasks, createTask, updateTaskStatus };
