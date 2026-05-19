const Job = require('../../models/Job');
const Application = require('../../models/Application');

const getDashboardStats = async (companyId) => {
  // All job IDs owned by this company
  const ownedJobIds = await Job.find({ createdBy: companyId }).distinct('_id');

  // Job counts + application stats + recent apps + top jobs — all in parallel
  const [
    totalJobs,
    openJobs,
    closedJobs,
    appStatusCounts,
    recentApplications,
    topJobsRaw,
  ] = await Promise.all([
    Job.countDocuments({ createdBy: companyId }),
    Job.countDocuments({ createdBy: companyId, status: 'open' }),
    Job.countDocuments({ createdBy: companyId, status: 'closed' }),

    // Single aggregation for all application status counts
    Application.aggregate([
      { $match: { job: { $in: ownedJobIds } } },
      { $group: { _id: '$status', count: { $sum: 1 } } },
    ]),

    // Latest 5 applications with full population
    Application.find({ job: { $in: ownedJobIds } })
      .sort('-createdAt')
      .limit(5)
      .populate('employee', 'fullName email avatar')
      .populate('job', 'title companyName location type')
      .populate('video', 'title thumbnailUrl duration skills')
      .lean(),

    // Top 5 jobs by application count
    Application.aggregate([
      { $match: { job: { $in: ownedJobIds } } },
      { $group: { _id: '$job', applicationsCount: { $sum: 1 } } },
      { $sort: { applicationsCount: -1 } },
      { $limit: 5 },
      {
        $lookup: {
          from: 'jobs',
          localField: '_id',
          foreignField: '_id',
          as: 'jobDoc',
        },
      },
      { $unwind: '$jobDoc' },
      {
        $project: {
          _id: 0,
          jobId: '$_id',
          title: '$jobDoc.title',
          status: '$jobDoc.status',
          applicationsCount: 1,
        },
      },
    ]),
  ]);

  // Flatten status counts into named fields
  const statusMap = {};
  for (const { _id, count } of appStatusCounts) {
    statusMap[_id] = count;
  }
  const totalApplications = appStatusCounts.reduce((s, r) => s + r.count, 0);

  return {
    totalJobs,
    openJobs,
    closedJobs,
    totalApplications,
    submittedApplications: statusMap.submitted || 0,
    viewedApplications: statusMap.viewed || 0,
    shortlistedApplications: statusMap.shortlisted || 0,
    rejectedApplications: statusMap.rejected || 0,
    recentApplications,
    topJobs: topJobsRaw,
  };
};

module.exports = { getDashboardStats };
