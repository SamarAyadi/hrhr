const Job = require('../../models/Job');
const { parsePagination } = require('../../utils/pagination');

const JOB_TYPES = ['full-time', 'part-time', 'internship', 'freelance', 'contract'];

const createJob = async (companyId, data) => {
  const job = await Job.create({ ...data, createdBy: companyId });
  return job;
};

const getCompanyJobs = async (companyId, query = {}) => {
  const pagination = parsePagination(query, { limit: 10, sort: '-createdAt' });
  const { skip, limit, sort, buildMeta } = pagination;

  const filter = { createdBy: companyId };

  if (query.status && ['open', 'closed'].includes(query.status)) {
    filter.status = query.status;
  }

  if (query.type && JOB_TYPES.includes(query.type)) {
    filter.type = query.type;
  }

  if (query.search) {
    const regex = new RegExp(query.search.trim(), 'i');
    filter.$or = [{ title: regex }, { description: regex }, { skills: regex }];
  }

  const [items, totalItems] = await Promise.all([
    Job.find(filter).sort(sort).skip(skip).limit(limit).lean(),
    Job.countDocuments(filter),
  ]);

  return { items, pagination: buildMeta(totalItems) };
};

const getCompanyJobById = async (companyId, jobId) => {
  const job = await Job.findOne({ _id: jobId, createdBy: companyId }).lean();
  if (!job) {
    const err = new Error('Job not found.');
    err.statusCode = 404;
    throw err;
  }
  return job;
};

const updateJob = async (companyId, jobId, updates) => {
  const job = await Job.findOne({ _id: jobId, createdBy: companyId });
  if (!job) {
    const err = new Error('Job not found.');
    err.statusCode = 404;
    throw err;
  }

  const ALLOWED = [
    'title', 'description', 'companyName', 'location', 'type',
    'skills', 'salaryMin', 'salaryMax', 'currency', 'status',
  ];

  const patch = {};
  for (const key of ALLOWED) {
    if (updates[key] !== undefined) patch[key] = updates[key];
  }

  const updated = await Job.findByIdAndUpdate(
    jobId,
    { $set: patch },
    { new: true }
  );

  return updated;
};

const deleteJob = async (companyId, jobId) => {
  const job = await Job.findOneAndDelete({ _id: jobId, createdBy: companyId });
  if (!job) {
    const err = new Error('Job not found.');
    err.statusCode = 404;
    throw err;
  }
};

module.exports = { createJob, getCompanyJobs, getCompanyJobById, updateJob, deleteJob };
