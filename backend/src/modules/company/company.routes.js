const { Router } = require('express');
const { getMyProfile, updateMyProfile } = require('./company.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect, restrictTo('company'));

router.get('/me/profile', getMyProfile);
router.put('/me/profile', updateMyProfile);

module.exports = router;
