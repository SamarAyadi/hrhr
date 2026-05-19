const Notification = require('../../models/Notification');
const { parsePagination } = require('../../utils/pagination');

const getMyNotifications = async (userId, query = {}) => {
  const pagination = parsePagination(query, { limit: 20, sort: '-createdAt' });
  const { skip, limit, sort, buildMeta } = pagination;

  const filter = { recipient: userId };
  if (query.isRead !== undefined) {
    filter.isRead = query.isRead === 'true';
  }

  const [items, totalItems] = await Promise.all([
    Notification.find(filter).sort(sort).skip(skip).limit(limit).lean(),
    Notification.countDocuments(filter),
  ]);

  return { items, pagination: buildMeta(totalItems) };
};

const markAsRead = async (userId, notificationId) => {
  const notification = await Notification.findById(notificationId);
  if (!notification) {
    const err = new Error('Notification not found.');
    err.statusCode = 404;
    throw err;
  }
  if (notification.recipient.toString() !== userId.toString()) {
    const err = new Error('Forbidden. You can only mark your own notifications as read.');
    err.statusCode = 403;
    throw err;
  }
  if (notification.isRead) return notification;
  notification.isRead = true;
  await notification.save();
  return notification;
};

const markAllAsRead = async (userId) => {
  const result = await Notification.updateMany(
    { recipient: userId, isRead: false },
    { $set: { isRead: true } }
  );
  return { modifiedCount: result.modifiedCount };
};

const seedNotifications = async (userId) => {
  const samples = [
    {
      recipient: userId,
      type: 'application',
      title: 'Application Viewed',
      message: 'CloudStack Ltd. has viewed your application for Node.js Backend Developer.',
      data: { jobTitle: 'Node.js Backend Developer', companyName: 'CloudStack Ltd.' },
    },
    {
      recipient: userId,
      type: 'job',
      title: 'New Job Match',
      message: 'A new Flutter Developer position was posted matching your skills.',
      data: { skills: ['Flutter', 'Dart'] },
    },
    {
      recipient: userId,
      type: 'system',
      title: 'Welcome to HR App',
      message: 'Your profile is complete. Start applying to jobs with your video profile!',
      data: {},
    },
  ];

  await Notification.insertMany(samples);
  return samples.length;
};

module.exports = { getMyNotifications, markAsRead, markAllAsRead, seedNotifications };
