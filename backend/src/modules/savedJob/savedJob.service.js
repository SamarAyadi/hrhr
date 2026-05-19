const SavedJob = require('../../models/SavedJob');
const Job = require('../../models/Job');
const { parsePagination } = require('../../utils/pagination');

const saveJob = async (employeeId, jobId) => {
  const job = await Job.findById(jobId);
  if (!job || job.status !== 'open') {
    const err = new Error('Job not found or is no longer open.');
    err.statusCode = 404;
    throw err;
  }

  const existing = await SavedJob.findOne({ employee: employeeId, job: jobId });
  if (existing) {
    const err = new Error('Job is already saved.');
    err.statusCode = 409;
    throw err;
  }

  const saved = await SavedJob.create({ employee: employeeId, job: jobId });
  return saved.populate('job', 'title companyName location type status skills salaryMin salaryMax currency');
};

const unsaveJob = async (employeeId, jobId) => {
  const saved = await SavedJob.findOneAndDelete({ employee: employeeId, job: jobId });
  if (!saved) {
    const err = new Error('Saved job not found.');
    err.statusCode = 404;
    throw err;
  }
};

const getMySavedJobs = async (employeeId, query = {}) => {
  const pagination = parsePagination(query, { limit: 10, sort: '-createdAt' });
  const { skip, limit, sort, buildMeta } = pagination;

  const filter = { employee: employeeId };

  const [items, totalItems] = await Promise.all([
    SavedJob.find(filter)
      .populate('job', 'title companyName location type status skills salaryMin salaryMax currency')
      .sort(sort)
      .skip(skip)
      .limit(limit)
      .lean(),
    SavedJob.countDocuments(filter),
  ]);

  return { items, pagination: buildMeta(totalItems) };
};

module.exports = { saveJob, unsaveJob, getMySavedJobs };
