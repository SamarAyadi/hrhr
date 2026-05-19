const CompanyProfile = require('../../models/CompanyProfile');
const User = require('../../models/User');

const COMPLETION_FIELDS = ['companyName', 'industry', 'description', 'location'];

const checkCompletion = (profile) =>
  COMPLETION_FIELDS.every((f) => profile[f] && profile[f].toString().trim() !== '');

const getOrCreateProfile = async (userId) => {
  let profile = await CompanyProfile.findOne({ user: userId });
  if (!profile) {
    const user = await User.findById(userId);
    profile = await CompanyProfile.create({
      user: userId,
      companyName: user.fullName,
    });
  }
  return profile;
};

const updateProfile = async (userId, updates) => {
  const profile = await CompanyProfile.findOne({ user: userId });
  if (!profile) {
    const user = await User.findById(userId);
    await CompanyProfile.create({ user: userId, companyName: user.fullName });
  }

  const ALLOWED = [
    'companyName', 'industry', 'description', 'website',
    'location', 'size', 'foundedYear',
  ];

  const patch = {};
  for (const key of ALLOWED) {
    if (updates[key] !== undefined) patch[key] = updates[key];
  }

  const merged = Object.assign(
    profile ? profile.toObject() : {},
    patch
  );
  patch.isProfileCompleted = checkCompletion(merged);

  const updated = await CompanyProfile.findOneAndUpdate(
    { user: userId },
    { $set: patch },
    { new: true, upsert: true }
  );

  return updated;
};

module.exports = { getOrCreateProfile, updateProfile };
