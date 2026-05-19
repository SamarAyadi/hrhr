const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const jobService = require('./job.service');

const getJobs = asyncHandler(async (req, res) => {
  const result = await jobService.getJobs(req.query);
  return success(res, result, 'Jobs fetched successfully.');
});

const getJobById = asyncHandler(async (req, res) => {
  const job = await jobService.getJobById(req.params.id);
  return success(res, job, 'Job fetched successfully.');
});

const devSeed = asyncHandler(async (req, res) => {
  if (process.env.NODE_ENV === 'production') {
    return res.status(403).json({
      success: false,
      message: 'Seeding is not allowed in production.',
      data: null,
      error: null,
    });
  }
  const jobs = await jobService.seedJobs();
  return success(res, { count: jobs.length }, `Seeded ${jobs.length} jobs successfully.`, 201);
});

module.exports = { getJobs, getJobById, devSeed };
