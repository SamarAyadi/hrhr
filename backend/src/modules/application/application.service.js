const Application = require('../../models/Application');
const Job = require('../../models/Job');
const Video = require('../../models/Video');
const { parsePagination } = require('../../utils/pagination');

const ALLOWED_STATUSES = ['submitted', 'viewed', 'shortlisted', 'rejected'];

const createApplication = async (employeeId, data) => {
  const { jobId, videoId, coverMessage = '' } = data;

  // Validate job exists and is open
  const job = await Job.findById(jobId);
  if (!job || job.status !== 'open') {
    const err = new Error('Job not found or is no longer open.');
    err.statusCode = 404;
    throw err;
  }

  // Validate video exists, is active, and belongs to this employee
  const video = await Video.findById(videoId);
  if (!video || video.status !== 'active') {
    const err = new Error('Video not found.');
    err.statusCode = 404;
    throw err;
  }
  if (video.owner.toString() !== employeeId.toString()) {
    const err = new Error('Forbidden. You can only apply with your own videos.');
    err.statusCode = 403;
    throw err;
  }

  // Check for duplicate application (belt-and-suspenders alongside the unique index)
  const existing = await Application.findOne({ employee: employeeId, job: jobId });
  if (existing) {
    const err = new Error('You have already applied to this job.');
    err.statusCode = 409;
    throw err;
  }

  const application = await Application.create({
    employee: employeeId,
    job: jobId,
    video: videoId,
    coverMessage,
  });

  return application.populate([
    { path: 'job', select: 'title companyName location type' },
    { path: 'video', select: 'title thumbnailUrl duration' },
  ]);
};

const getMyApplications = async (employeeId, query = {}) => {
  const pagination = parsePagination(query, { limit: 10, sort: '-createdAt' });
  const { skip, limit, sort, buildMeta } = pagination;

  const filter = { employee: employeeId };
  if (query.status && ALLOWED_STATUSES.includes(query.status)) {
    filter.status = query.status;
  }

  const [items, totalItems] = await Promise.all([
    Application.find(filter)
      .populate('job', 'title companyName location type status')
      .populate('video', 'title thumbnailUrl duration skills')
      .sort(sort)
      .skip(skip)
      .limit(limit)
      .lean(),
    Application.countDocuments(filter),
  ]);

  return { items, pagination: buildMeta(totalItems) };
};

const getApplicationById = async (applicationId, employeeId) => {
  const application = await Application.findById(applicationId)
    .populate('job', 'title companyName location type status skills salaryMin salaryMax currency')
    .populate('video', 'title description thumbnailUrl videoUrl duration skills visibility');

  if (!application) {
    const err = new Error('Application not found.');
    err.statusCode = 404;
    throw err;
  }

  if (application.employee.toString() !== employeeId.toString()) {
    const err = new Error('Forbidden. You can only view your own applications.');
    err.statusCode = 403;
    throw err;
  }

  return application;
};

module.exports = { createApplication, getMyApplications, getApplicationById };
