const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const employeeService = require('./employee.service');
const { updateProfileSchema } = require('./employee.validator');

const getMyProfile = asyncHandler(async (req, res) => {
  const profile = await employeeService.getOrCreateProfile(req.user._id);
  return success(res, profile, 'Profile fetched successfully.');
});

const updateMyProfile = asyncHandler(async (req, res) => {
  const { error, value } = updateProfileSchema.validate(req.body, {
    abortEarly: false,
  });

  if (error) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed.',
      data: null,
      error: error.details.map((d) => d.message),
    });
  }

  const profile = await employeeService.updateProfile(req.user._id, value);
  return success(res, profile, 'Profile updated successfully.');
});

module.exports = { getMyProfile, updateMyProfile };
