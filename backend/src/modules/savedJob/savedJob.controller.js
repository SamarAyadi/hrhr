const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const savedJobService = require('./savedJob.service');

const saveJob = asyncHandler(async (req, res) => {
  const saved = await savedJobService.saveJob(req.user._id, req.params.jobId);
  return success(res, saved, 'Job saved successfully.', 201);
});

const unsaveJob = asyncHandler(async (req, res) => {
  await savedJobService.unsaveJob(req.user._id, req.params.jobId);
  return success(res, null, 'Saved job removed successfully.');
});

const getMySavedJobs = asyncHandler(async (req, res) => {
  const result = await savedJobService.getMySavedJobs(req.user._id, req.query);
  return success(res, result, 'Saved jobs fetched successfully.');
});

module.exports = { saveJob, unsaveJob, getMySavedJobs };
