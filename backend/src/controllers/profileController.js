const PatientProfile = require('../models/PatientProfile');

// @route   POST /api/profile/questionnaire
// @desc    Caregiver submits patient profile questionnaire
const saveQuestionnaire = async (req, res) => {
  try {
    if (req.user.role !== 'caregiver') {
      return res.status(403).json({ message: 'Only caregivers can submit questionnaires' });
    }

    const { 
      patientId, dailyRoutine, medicalConditions, 
      medicationSchedule, behaviorPatterns, importantPeople, specialNotes,
      habits, moodTriggers, assistantStyle, dailyGoals
    } = req.body;

    if (!patientId) {
      return res.status(400).json({ message: 'patientId is required' });
    }

    // Upsert: create or update
    const profile = await PatientProfile.findOneAndUpdate(
      { patientId },
      {
        patientId,
        caregiverId: req.user._id,
        dailyRoutine: dailyRoutine || '',
        medicalConditions: medicalConditions || [],
        medicationSchedule: medicationSchedule || [],
        behaviorPatterns: behaviorPatterns || '',
        importantPeople: importantPeople || [],
        specialNotes: specialNotes || '',
        // Phase 5 Fields
        habits: habits || [],
        moodTriggers: moodTriggers || [],
        assistantStyle: assistantStyle || 'comforting',
        dailyGoals: dailyGoals || { steps: 0, water: 0, medsCompleted: 0, totalMeds: 0 }
      },
      { upsert: true, new: true, runValidators: true }
    );

    res.status(201).json(profile);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   GET /api/profile/:patientId
// @desc    Get patient profile
const getProfile = async (req, res) => {
  try {
    const { patientId } = req.params;
    const profile = await PatientProfile.findOne({ patientId });

    if (!profile) {
      return res.status(404).json({ message: 'Profile not found' });
    }

    res.json(profile);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = { saveQuestionnaire, getProfile };
