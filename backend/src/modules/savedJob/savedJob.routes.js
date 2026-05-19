const { Router } = require('express');
const { saveJob, unsaveJob, getMySavedJobs } = require('./savedJob.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect, restrictTo('employee'));

router.get('/me', getMySavedJobs);
router.post('/:jobId', saveJob);
router.delete('/:jobId', unsaveJob);

module.exports = router;
