const Job = require('../../models/Job');
const { parsePagination } = require('../../utils/pagination');

const JOB_TYPES = ['full-time', 'part-time', 'internship', 'freelance', 'contract'];

const getJobs = async (query = {}) => {
  const pagination = parsePagination(query, { limit: 10, sort: '-createdAt' });
  const { skip, limit, sort, buildMeta } = pagination;

  const filter = { status: 'open' };

  if (query.skill) {
    filter.skills = { $regex: new RegExp(query.skill.trim(), 'i') };
  }

  if (query.location) {
    filter.location = { $regex: new RegExp(query.location.trim(), 'i') };
  }

  if (query.type && JOB_TYPES.includes(query.type)) {
    filter.type = query.type;
  }

  if (query.search) {
    const regex = new RegExp(query.search.trim(), 'i');
    filter.$or = [
      { title: regex },
      { description: regex },
      { companyName: regex },
      { skills: regex },
    ];
  }

  const [items, totalItems] = await Promise.all([
    Job.find(filter).sort(sort).skip(skip).limit(limit).lean(),
    Job.countDocuments(filter),
  ]);

  return { items, pagination: buildMeta(totalItems) };
};

const getJobById = async (jobId) => {
  const job = await Job.findById(jobId).lean();
  if (!job || job.status === 'closed') {
    const err = new Error('Job not found.');
    err.statusCode = 404;
    throw err;
  }
  return job;
};

const seedJobs = async () => {
  await Job.deleteMany({});

  const jobs = [
    {
      title: 'Flutter Developer',
      description: 'We are looking for an experienced Flutter developer to build cross-platform mobile applications for iOS and Android. You will work closely with our product and design teams to deliver polished user experiences.',
      companyName: 'MobileCraft Inc.',
      location: 'Remote',
      type: 'full-time',
      skills: ['Flutter', 'Dart', 'Firebase', 'REST APIs'],
      salaryMin: 60000,
      salaryMax: 90000,
      currency: 'USD',
    },
    {
      title: 'Node.js Backend Developer',
      description: 'Join our engineering team to build and maintain high-performance REST APIs using Node.js and Express. Experience with MongoDB and cloud infrastructure is a plus.',
      companyName: 'CloudStack Ltd.',
      location: 'Istanbul, Turkey',
      type: 'full-time',
      skills: ['Node.js', 'Express', 'MongoDB', 'Docker'],
      salaryMin: 40000,
      salaryMax: 65000,
      currency: 'USD',
    },
    {
      title: 'React Native Developer',
      description: 'Contract position for a skilled React Native developer to help us modernize our existing mobile application. Must be comfortable working independently with minimal supervision.',
      companyName: 'AppWorks GmbH',
      location: 'London, UK',
      type: 'contract',
      skills: ['React Native', 'JavaScript', 'Redux', 'TypeScript'],
      salaryMin: 500,
      salaryMax: 800,
      currency: 'GBP',
    },
    {
      title: 'UI/UX Designer',
      description: 'Part-time UI/UX designer needed to help us craft intuitive interfaces for our HR platform. Proficiency in Figma is required. A portfolio of mobile app designs is a strong advantage.',
      companyName: 'DesignHive Studio',
      location: 'Berlin, Germany',
      type: 'part-time',
      skills: ['Figma', 'UI Design', 'UX Research', 'Prototyping'],
      salaryMin: 25000,
      salaryMax: 40000,
      currency: 'EUR',
    },
    {
      title: 'DevOps Engineer',
      description: 'We are hiring a DevOps engineer to manage our CI/CD pipelines, cloud infrastructure on AWS, and container orchestration with Kubernetes. Strong scripting skills required.',
      companyName: 'InfraScale Corp.',
      location: 'New York, USA',
      type: 'full-time',
      skills: ['AWS', 'Kubernetes', 'Docker', 'Terraform', 'CI/CD'],
      salaryMin: 95000,
      salaryMax: 130000,
      currency: 'USD',
    },
  ];

  const created = await Job.insertMany(jobs);
  return created;
};

module.exports = { getJobs, getJobById, seedJobs };
