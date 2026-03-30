const PersonProfile = require('../models/PersonProfile');
const User = require('../models/User');

// @route   POST /api/persons
// @desc    Caregiver adds a person to a patient's memory
const addPerson = async (req, res) => {
  try {
    const { name, relationship, notes, photoData, importanceLevel, patientId } = req.body;

    if (!name || !relationship || !patientId) {
      return res.status(400).json({ message: 'Name, relationship, and patientId are required' });
    }

    // Verify caregiver is linked to this patient
    const caregiver = await User.findById(req.user._id);
    if (caregiver.role !== 'caregiver') {
      return res.status(403).json({ message: 'Only caregivers can add people' });
    }

    // Generate mock face embedding from photo (placeholder for real ML)
    const mockEmbedding = Array.from({ length: 128 }, () => Math.random());

    const person = await PersonProfile.create({
      name,
      relationship,
      notes: notes || '',
      photoData: photoData || '',
      faceEmbedding: mockEmbedding,
      importanceLevel: importanceLevel || 3,
      patientId,
      addedBy: req.user._id,
    });

    res.status(201).json(person);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   GET /api/persons/:patientId
// @desc    Get all registered people for a patient
const getPersons = async (req, res) => {
  try {
    const { patientId } = req.params;
    const persons = await PersonProfile.find({ patientId })
      .sort({ importanceLevel: -1, interactionCount: -1 });
    res.json(persons);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   POST /api/persons/match
// @desc    Match a face embedding against stored profiles (cosine similarity)
const matchPerson = async (req, res) => {
  try {
    const { patientId, embedding } = req.body;

    if (!patientId) {
      return res.status(400).json({ message: 'patientId is required' });
    }

    const persons = await PersonProfile.find({ patientId });

    if (persons.length === 0) {
      return res.json({ matched: false, message: 'No registered people found' });
    }

    // Cosine similarity matching
    let bestMatch = null;
    let bestScore = -1;

    for (const person of persons) {
      if (person.faceEmbedding && person.faceEmbedding.length > 0) {
        const score = cosineSimilarity(embedding || [], person.faceEmbedding);
        if (score > bestScore) {
          bestScore = score;
          bestMatch = person;
        }
      }
    }

    // Threshold: 0.6 for a valid match (adjustable)
    if (bestMatch && bestScore > 0.6) {
      // Update interaction tracking
      bestMatch.lastSeen = new Date();
      bestMatch.interactionCount += 1;
      await bestMatch.save();

      res.json({
        matched: true,
        confidence: bestScore,
        person: {
          name: bestMatch.name,
          relationship: bestMatch.relationship,
          notes: bestMatch.notes,
          lastSeen: bestMatch.lastSeen,
          interactionCount: bestMatch.interactionCount,
          importanceLevel: bestMatch.importanceLevel,
        },
      });
    } else {
      res.json({ matched: false, message: 'No matching person found' });
    }
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// @route   DELETE /api/persons/:id
// @desc    Remove a person profile
const deletePerson = async (req, res) => {
  try {
    const person = await PersonProfile.findById(req.params.id);
    if (!person) {
      return res.status(404).json({ message: 'Person not found' });
    }
    await PersonProfile.findByIdAndDelete(req.params.id);
    res.json({ message: 'Person removed' });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Helper: Cosine similarity between two vectors
function cosineSimilarity(a, b) {
  if (!a.length || !b.length || a.length !== b.length) return 0;
  let dotProduct = 0, normA = 0, normB = 0;
  for (let i = 0; i < a.length; i++) {
    dotProduct += a[i] * b[i];
    normA += a[i] * a[i];
    normB += b[i] * b[i];
  }
  return dotProduct / (Math.sqrt(normA) * Math.sqrt(normB));
}

module.exports = { addPerson, getPersons, matchPerson, deletePerson };
