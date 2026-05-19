const Application = require('../../models/Application');
const Job = require('../../models/Job');
const Notification = require('../../models/Notification');
const { parsePagination } = require('../../utils/pagination');

const ALLOWED_STATUSES = ['submitted', 'viewed', 'shortlisted', 'rejected'];

const getCompanyApplications = async (companyId, query = {}) => {
  const pagination = parsePagination(query, { limit: 10, sort: '-createdAt' });
  const { skip, limit, sort, buildMeta } = pagination;

  // Scope to jobs owned by this company
  const jobFilter = { createdBy: companyId };
  if (query.jobId) jobFilter._id = query.jobId;
  const ownedJobIds = await Job.find(jobFilter).distinct('_id');

  const filter = { job: { $in: ownedJobIds } };
  if (query.status && ALLOWED_STATUSES.includes(query.status)) {
    filter.status = query.status;
  }

  const [items, totalItems] = await Promise.all([
    Application.find(filter)
      .populate('employee', 'fullName email avatar')
      .populate('job', 'title companyName location type')
      .populate('video', 'title videoUrl thumbnailUrl duration skills')
      .sort(sort)
      .skip(skip)
      .limit(limit)
      .lean(),
    Application.countDocuments(filter),
  ]);

  return { items, pagination: buildMeta(totalItems) };
};

const getCompanyApplicationById = async (companyId, applicationId) => {
  const application = await Application.findById(applicationId)
    .populate('employee', 'fullName email avatar')
    .populate('job', 'title companyName location type status skills salaryMin salaryMax currency createdBy')
    .populate('video', 'title videoUrl thumbnailUrl duration skills visibility');

  if (!application) {
    const err = new Error('Application not found.');
    err.statusCode = 404;
    throw err;
  }

  const jobCreatedBy = application.job && application.job.createdBy
    ? application.job.createdBy.toString()
    : null;

  if (jobCreatedBy !== companyId.toString()) {
    const err = new Error('Application not found.');
    err.statusCode = 404;
    throw err;
  }

  return application;
};

const updateApplicationStatus = async (companyId, applicationId, newStatus) => {
  const application = await Application.findById(applicationId)
    .populate('job', 'title companyName createdBy');

  if (!application) {
    const err = new Error('Application not found.');
    err.statusCode = 404;
    throw err;
  }

  const jobCreatedBy = application.job && application.job.createdBy
    ? application.job.createdBy.toString()
    : null;

  if (jobCreatedBy !== companyId.toString()) {
    const err = new Error('Application not found.');
    err.statusCode = 404;
    throw err;
  }

  application.status = newStatus;
  await application.save();

  // Fire-and-forget notification to the employee
  Notification.create({
    recipient: application.employee,
    type: 'application',
    title: 'Application status updated',
    message: `Your application status changed to ${newStatus}.`,
    data: {
      applicationId: application._id,
      jobId: application.job._id,
      jobTitle: application.job.title,
      status: newStatus,
    },
  }).catch(() => {});

  return Application.findById(applicationId)
    .populate('employee', 'fullName email avatar')
    .populate('job', 'title companyName location type')
    .populate('video', 'title videoUrl thumbnailUrl duration skills')
    .lean();
};

module.exports = { getCompanyApplications, getCompanyApplicationById, updateApplicationStatus };
