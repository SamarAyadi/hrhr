const { Router } = require('express');
const { getMyNotifications, markAsRead, markAllAsRead, devSeed } = require('./notification.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect, restrictTo('employee'));

router.get('/me', getMyNotifications);
router.patch('/read-all', markAllAsRead);
router.patch('/:id/read', markAsRead);
router.post('/dev-seed', devSeed);

module.exports = router;
