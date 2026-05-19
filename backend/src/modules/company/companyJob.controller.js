const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const companyJobService = require('./companyJob.service');
const { createJobSchema, updateJobSchema } = require('./companyJob.validator');

const createJob = asyncHandler(async (req, res) => {
  const { error, value } = createJobSchema.validate(req.body, { abortEarly: false });
  if (error) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed.',
      data: null,
      error: error.details.map((d) => d.message),
    });
  }
  const job = await companyJobService.createJob(req.user._id, value);
  return success(res, job, 'Job created successfully.', 201);
});

const getMyJobs = asyncHandler(async (req, res) => {
  const result = await companyJobService.getCompanyJobs(req.user._id, req.query);
  return success(res, result, 'Jobs fetched successfully.');
});

const getMyJobById = asyncHandler(async (req, res) => {
  const job = await companyJobService.getCompanyJobById(req.user._id, req.params.id);
  return success(res, job, 'Job fetched successfully.');
});

const updateJob = asyncHandler(async (req, res) => {
  const { error, value } = updateJobSchema.validate(req.body, { abortEarly: false });
  if (error) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed.',
      data: null,
      error: error.details.map((d) => d.message),
    });
  }
  const job = await companyJobService.updateJob(req.user._id, req.params.id, value);
  return success(res, job, 'Job updated successfully.');
});

const deleteJob = asyncHandler(async (req, res) => {
  await companyJobService.deleteJob(req.user._id, req.params.id);
  return success(res, null, 'Job deleted successfully.');
});

module.exports = { createJob, getMyJobs, getMyJobById, updateJob, deleteJob };
