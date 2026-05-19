const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const companyApplicationService = require('./companyApplication.service');
const { updateStatusSchema } = require('./companyApplication.validator');

const getCompanyApplications = asyncHandler(async (req, res) => {
  const result = await companyApplicationService.getCompanyApplications(req.user._id, req.query);
  return success(res, result, 'Applications fetched successfully.');
});

const getCompanyApplicationById = asyncHandler(async (req, res) => {
  const application = await companyApplicationService.getCompanyApplicationById(
    req.user._id,
    req.params.id
  );
  return success(res, application, 'Application fetched successfully.');
});

const updateApplicationStatus = asyncHandler(async (req, res) => {
  const { error, value } = updateStatusSchema.validate(req.body, { abortEarly: false });
  if (error) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed.',
      data: null,
      error: error.details.map((d) => d.message),
    });
  }
  const application = await companyApplicationService.updateApplicationStatus(
    req.user._id,
    req.params.id,
    value.status
  );
  return success(res, application, 'Application status updated successfully.');
});

module.exports = { getCompanyApplications, getCompanyApplicationById, updateApplicationStatus };
