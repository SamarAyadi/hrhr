const Joi = require('joi');

const updateStatusSchema = Joi.object({
  status: Joi.string()
    .valid('viewed', 'shortlisted', 'rejected')
    .required()
    .messages({
      'any.only': 'Status must be one of: viewed, shortlisted, rejected.',
      'any.required': 'Status is required.',
    }),
});

module.exports = { updateStatusSchema };
