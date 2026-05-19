const { Router } = require('express');
const { createApplication, getMyApplications, getApplicationById } = require('./application.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect, restrictTo('employee'));

router.post('/', createApplication);
router.get('/me', getMyApplications);
router.get('/:id', getApplicationById);

module.exports = router;
