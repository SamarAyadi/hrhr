const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const { getDashboardStats } = require('./companyDashboard.service');

const getDashboard = asyncHandler(async (req, res) => {
  const stats = await getDashboardStats(req.user._id);
  return success(res, stats, 'Dashboard fetched successfully.');
});

module.exports = { getDashboard };
