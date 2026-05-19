const Video = require('../../models/Video');
const EmployeeProfile = require('../../models/EmployeeProfile');
const { parsePagination } = require('../../utils/pagination');

const getFeedVideos = async (query = {}) => {
  const pagination = parsePagination(query, { limit: 10, sort: '-createdAt' });
  const { skip, limit, sort, buildMeta } = pagination;

  const filter = { visibility: 'public', status: 'active' };

  // Skill filter — case-insensitive match against the skills array
  if (query.skill) {
    filter.skills = { $regex: new RegExp(query.skill.trim(), 'i') };
  }

  // Location filter — resolve matching owner IDs from EmployeeProfile
  if (query.location) {
    const profiles = await EmployeeProfile.find(
      { location: { $regex: new RegExp(query.location.trim(), 'i') } },
      'user'
    ).lean();
    filter.owner = { $in: profiles.map((p) => p.user) };
  }

  // Text search — matches title, description, or skills
  if (query.search) {
    const regex = new RegExp(query.search.trim(), 'i');
    filter.$or = [
      { title: regex },
      { description: regex },
      { skills: regex },
    ];
  }

  const [items, totalItems] = await Promise.all([
    Video.find(filter)
      .populate('owner', 'fullName avatar role')
      .sort(sort)
      .skip(skip)
      .limit(limit)
      .lean(),
    Video.countDocuments(filter),
  ]);

  return { items, pagination: buildMeta(totalItems) };
};

module.exports = { getFeedVideos };
