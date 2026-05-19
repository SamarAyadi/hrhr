const { Router } = require('express');
const { getMyProfile, updateMyProfile } = require('./employee.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect, restrictTo('employee'));

router.get('/me/profile', getMyProfile);
router.put('/me/profile', updateMyProfile);

module.exports = router;
