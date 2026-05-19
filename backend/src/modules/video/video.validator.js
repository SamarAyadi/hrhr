const Joi = require('joi');

const uploadVideoSchema = Joi.object({
  title: Joi.string().trim().min(1).max(200).required().messages({
    'string.empty': 'Title must not be empty.',
    'string.max': 'Title must be at most 200 characters.',
    'any.required': 'Title is required.',
  }),
  description: Joi.string().max(2000).allow('').messages({
    'string.max': 'Description must be at most 2000 characters.',
  }),
  skills: Joi.array().items(Joi.string().trim()).max(20).messages({
    'array.max': 'You can tag at most 20 skills.',
  }),
  visibility: Joi.string().valid('public', 'private').default('public'),
});

module.exports = { uploadVideoSchema };
