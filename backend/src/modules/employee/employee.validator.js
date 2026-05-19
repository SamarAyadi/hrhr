const Joi = require('joi');

const updateProfileSchema = Joi.object({
  headline: Joi.string().max(200).allow('').messages({
    'string.max': 'Headline must be at most 200 characters.',
  }),
  bio: Joi.string().max(2000).allow('').messages({
    'string.max': 'Bio must be at most 2000 characters.',
  }),
  skills: Joi.array().items(Joi.string().trim()).max(30).messages({
    'array.max': 'You can add at most 30 skills.',
  }),
  location: Joi.string().max(100).allow('').messages({
    'string.max': 'Location must be at most 100 characters.',
  }),
  experienceLevel: Joi.string()
    .valid('student', 'junior', 'mid', 'senior')
    .messages({
      'any.only': 'Experience level must be student, junior, mid, or senior.',
    }),
  education: Joi.string().max(500).allow(''),
  experience: Joi.string().max(2000).allow(''),
  portfolioUrl: Joi.string().uri().allow('').messages({
    'string.uri': 'Portfolio URL must be a valid URL.',
  }),
  linkedinUrl: Joi.string().uri().allow('').messages({
    'string.uri': 'LinkedIn URL must be a valid URL.',
  }),
  githubUrl: Joi.string().uri().allow('').messages({
    'string.uri': 'GitHub URL must be a valid URL.',
  }),
  phone: Joi.string().max(20).allow(''),
});

module.exports = { updateProfileSchema };
