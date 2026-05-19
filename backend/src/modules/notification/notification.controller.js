const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const notificationService = require('./notification.service');

const getMyNotifications = asyncHandler(async (req, res) => {
  const result = await notificationService.getMyNotifications(req.user._id, req.query);
  return success(res, result, 'Notifications fetched successfully.');
});

const markAsRead = asyncHandler(async (req, res) => {
  const notification = await notificationService.markAsRead(req.user._id, req.params.id);
  return success(res, notification, 'Notification marked as read.');
});

const markAllAsRead = asyncHandler(async (req, res) => {
  const result = await notificationService.markAllAsRead(req.user._id);
  return success(res, result, 'All notifications marked as read.');
});

const devSeed = asyncHandler(async (req, res) => {
  if (process.env.NODE_ENV === 'production') {
    const err = new Error('Seed endpoint is disabled in production.');
    err.statusCode = 403;
    throw err;
  }
  const count = await notificationService.seedNotifications(req.user._id);
  return success(res, { seeded: count }, `${count} notifications seeded successfully.`, 201);
});

module.exports = { getMyNotifications, markAsRead, markAllAsRead, devSeed };
