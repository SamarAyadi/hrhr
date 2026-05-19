const Joi = require('joi');

const objectId = Joi.string()
  .pattern(/^[a-f\d]{24}$/i)
  .message('Must be a valid MongoDB ObjectId.');

const createApplicationSchema = Joi.object({
  jobId: objectId.required().messages({ 'any.required': 'jobId is required.' }),
  videoId: objectId.required().messages({ 'any.required': 'videoId is required.' }),
  coverMessage: Joi.string().max(2000).allow(''),
});

module.exports = { createApplicationSchema };
