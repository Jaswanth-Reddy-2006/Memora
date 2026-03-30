const { checkMissedTasks, checkInactivity, checkAnomalies } = require('../services/monitorService');

// @route   POST /api/sim/trigger-monitor
const triggerMonitor = async (req, res) => {
  try {
    const io = req.app.get('io');
    const { type } = req.body;

    console.log(`🛠️ Simulation: Manually triggering ${type || 'all'} monitor(s)...`);

    switch (type) {
      case 'missed_tasks':
        await checkMissedTasks(io);
        break;
      case 'inactivity':
        await checkInactivity(io);
        break;
      case 'anomalies':
        await checkAnomalies(io);
        break;
      default:
        await checkMissedTasks(io);
        await checkInactivity(io);
        await checkAnomalies(io);
    }

    res.json({ message: `Monitor(s) triggered: ${type || 'all'}` });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = { triggerMonitor };
