const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const companyService = require('./company.service');
const { updateCompanyProfileSchema } = require('./company.validator');

const getMyProfile = asyncHandler(async (req, res) => {
  const profile = await companyService.getOrCreateProfile(req.user._id);
  return success(res, profile, 'Company profile fetched successfully.');
});

const updateMyProfile = asyncHandler(async (req, res) => {
  const { error, value } = updateCompanyProfileSchema.validate(req.body, { abortEarly: false });
  if (error) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed.',
      data: null,
      error: error.details.map((d) => d.message),
    });
  }
  const profile = await companyService.updateProfile(req.user._id, value);
  return success(res, profile, 'Company profile updated successfully.');
});

module.exports = { getMyProfile, updateMyProfile };
