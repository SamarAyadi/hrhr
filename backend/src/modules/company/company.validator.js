const Joi = require('joi');

const updateCompanyProfileSchema = Joi.object({
  companyName: Joi.string().trim().min(1).max(150).messages({
    'string.min': 'Company name must not be empty.',
    'string.max': 'Company name must be at most 150 characters.',
  }),
  industry: Joi.string().trim().max(100).allow('').messages({
    'string.max': 'Industry must be at most 100 characters.',
  }),
  description: Joi.string().trim().max(2000).allow('').messages({
    'string.max': 'Description must be at most 2000 characters.',
  }),
  website: Joi.string().trim().uri({ allowRelative: false }).allow('').messages({
    'string.uri': 'Website must be a valid URL.',
  }),
  location: Joi.string().trim().max(150).allow('').messages({
    'string.max': 'Location must be at most 150 characters.',
  }),
  size: Joi.string().valid('1-10', '11-50', '51-200', '201-500', '500+').messages({
    'any.only': 'Size must be one of: 1-10, 11-50, 51-200, 201-500, 500+.',
  }),
  foundedYear: Joi.number().integer().min(1800).max(new Date().getFullYear()).allow(null).messages({
    'number.min': 'Founded year must be 1800 or later.',
    'number.max': `Founded year must not exceed ${new Date().getFullYear()}.`,
  }),
}).min(1).messages({
  'object.min': 'At least one field is required.',
});

module.exports = { updateCompanyProfileSchema };
