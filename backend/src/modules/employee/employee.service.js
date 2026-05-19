const EmployeeProfile = require('../../models/EmployeeProfile');

const calculateIsProfileCompleted = (profile) => {
  return !!(
    profile.headline &&
    profile.bio &&
    profile.skills.length > 0 &&
    profile.location
  );
};

const formatProfile = (profile) => ({
  id: profile._id,
  user: profile.user,
  headline: profile.headline,
  bio: profile.bio,
  skills: profile.skills,
  location: profile.location,
  experienceLevel: profile.experienceLevel,
  education: profile.education,
  experience: profile.experience,
  portfolioUrl: profile.portfolioUrl,
  linkedinUrl: profile.linkedinUrl,
  githubUrl: profile.githubUrl,
  phone: profile.phone,
  isProfileCompleted: profile.isProfileCompleted,
  createdAt: profile.createdAt,
  updatedAt: profile.updatedAt,
});

const getOrCreateProfile = async (userId) => {
  let profile = await EmployeeProfile.findOne({ user: userId });
  if (!profile) {
    profile = await EmployeeProfile.create({ user: userId });
  }
  return formatProfile(profile);
};

const updateProfile = async (userId, data) => {
  let profile = await EmployeeProfile.findOne({ user: userId });
  if (!profile) {
    profile = await EmployeeProfile.create({ user: userId });
  }

  const allowedFields = [
    'headline', 'bio', 'skills', 'location', 'experienceLevel',
    'education', 'experience', 'portfolioUrl', 'linkedinUrl',
    'githubUrl', 'phone',
  ];

  allowedFields.forEach((field) => {
    if (data[field] !== undefined) {
      profile[field] = data[field];
    }
  });

  profile.isProfileCompleted = calculateIsProfileCompleted(profile);

  await profile.save();
  return formatProfile(profile);
};

module.exports = { getOrCreateProfile, updateProfile };
