const Joi = require('joi');

const JOB_TYPES = ['full-time', 'part-time', 'internship', 'freelance', 'contract'];
const JOB_STATUSES = ['open', 'closed'];

const createJobSchema = Joi.object({
  title: Joi.string().trim().min(2).max(200).required().messages({
    'string.min': 'Title must be at least 2 characters.',
    'string.max': 'Title must be at most 200 characters.',
    'any.required': 'Job title is required.',
  }),
  description: Joi.string().trim().min(10).max(5000).required().messages({
    'string.min': 'Description must be at least 10 characters.',
    'string.max': 'Description must be at most 5000 characters.',
    'any.required': 'Job description is required.',
  }),
  companyName: Joi.string().trim().min(1).max(150).required().messages({
    'any.required': 'Company name is required.',
  }),
  location: Joi.string().trim().max(150).allow('').default(''),
  type: Joi.string().valid(...JOB_TYPES).default('full-time').messages({
    'any.only': `Type must be one of: ${JOB_TYPES.join(', ')}.`,
  }),
  skills: Joi.array().items(Joi.string().trim()).default([]),
  salaryMin: Joi.number().min(0).allow(null).default(null),
  salaryMax: Joi.number().min(0).allow(null).default(null),
  currency: Joi.string().trim().max(10).default('USD'),
  status: Joi.string().valid(...JOB_STATUSES).default('open').messages({
    'any.only': 'Status must be "open" or "closed".',
  }),
});

const updateJobSchema = Joi.object({
  title: Joi.string().trim().min(2).max(200).messages({
    'string.min': 'Title must be at least 2 characters.',
    'string.max': 'Title must be at most 200 characters.',
  }),
  description: Joi.string().trim().min(10).max(5000).messages({
    'string.min': 'Description must be at least 10 characters.',
  }),
  companyName: Joi.string().trim().min(1).max(150),
  location: Joi.string().trim().max(150).allow(''),
  type: Joi.string().valid(...JOB_TYPES).messages({
    'any.only': `Type must be one of: ${JOB_TYPES.join(', ')}.`,
  }),
  skills: Joi.array().items(Joi.string().trim()),
  salaryMin: Joi.number().min(0).allow(null),
  salaryMax: Joi.number().min(0).allow(null),
  currency: Joi.string().trim().max(10),
  status: Joi.string().valid(...JOB_STATUSES).messages({
    'any.only': 'Status must be "open" or "closed".',
  }),
}).min(1).messages({
  'object.min': 'At least one field is required.',
});

module.exports = { createJobSchema, updateJobSchema };
