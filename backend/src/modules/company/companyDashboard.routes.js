const { Router } = require('express');
const { getDashboard } = require('./companyDashboard.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect, restrictTo('company'));

router.get('/', getDashboard);

module.exports = router;
