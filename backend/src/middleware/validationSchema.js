const Joi = require('joi');

const userRegisterSchema = Joi.object({
  name: Joi.string().min(2).max(50).required(),
  email: Joi.string().email().required(),
  password: Joi.string()
    .pattern(new RegExp('^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&])[A-Za-z\\d@$!%*?&]{8,}$'))
    .required()
    .messages({
      'string.pattern.base': 'Password must be 8+ characters with uppercase, lowercase, number, and special character.'
    }),
  role: Joi.string().valid('patient', 'caregiver').required()
});

const loginSchema = Joi.object({
  email: Joi.string().email().required(),
  password: Joi.string().required()
});

const taskSchema = Joi.object({
  title: Joi.string().min(3).max(100).required(),
  description: Joi.string().allow('', null).max(500),
  scheduledTime: Joi.date().required(),
  category: Joi.string().valid('medicine', 'exercise', 'appointment', 'other').required()
});

const locationSchema = Joi.object({
  lat: Joi.number().min(-90).max(90).required(),
  lng: Joi.number().min(-180).max(180).required()
});

const alertSchema = Joi.object({
  type: Joi.string().valid('missed_task', 'inactivity', 'emergency', 'fall_detected', 'geofence_breach').required(),
  title: Joi.string().required(),
  description: Joi.string().required(),
  severity: Joi.string().valid('low', 'medium', 'high', 'critical').default('medium')
});

const validateRequest = (schema) => {
  return (req, res, next) => {
    const { error } = schema.validate(req.body);
    if (error) {
      return res.status(400).json({ message: error.details[0].message });
    }
    next();
  };
};

module.exports = {
  userRegisterSchema,
  loginSchema,
  taskSchema,
  locationSchema,
  alertSchema,
  validateRequest
};
