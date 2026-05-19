const { Router } = require('express');
const { createJob, getMyJobs, getMyJobById, updateJob, deleteJob } = require('./companyJob.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect, restrictTo('company'));

router.post('/', createJob);
router.get('/', getMyJobs);
router.get('/:id', getMyJobById);
router.put('/:id', updateJob);
router.delete('/:id', deleteJob);

module.exports = router;
