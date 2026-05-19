const { Router } = require('express');
const {
  getCompanyApplications,
  getCompanyApplicationById,
  updateApplicationStatus,
} = require('./companyApplication.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect, restrictTo('company'));

router.get('/', getCompanyApplications);
router.get('/:id', getCompanyApplicationById);
router.patch('/:id/status', updateApplicationStatus);

module.exports = router;
