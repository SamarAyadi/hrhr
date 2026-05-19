const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const applicationService = require('./application.service');
const { createApplicationSchema } = require('./application.validator');

const createApplication = asyncHandler(async (req, res) => {
  const { error, value } = createApplicationSchema.validate(req.body, { abortEarly: false });
  if (error) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed.',
      data: null,
      error: error.details.map((d) => d.message),
    });
  }

  const application = await applicationService.createApplication(req.user._id, value);
  return success(res, application, 'Application submitted successfully.', 201);
});

const getMyApplications = asyncHandler(async (req, res) => {
  const result = await applicationService.getMyApplications(req.user._id, req.query);
  return success(res, result, 'Applications fetched successfully.');
});

const getApplicationById = asyncHandler(async (req, res) => {
  const application = await applicationService.getApplicationById(req.params.id, req.user._id);
  return success(res, application, 'Application fetched successfully.');
});

module.exports = { createApplication, getMyApplications, getApplicationById };
