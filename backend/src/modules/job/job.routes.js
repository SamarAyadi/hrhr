const { Router } = require('express');
const { getJobs, getJobById, devSeed } = require('./job.controller');
const { protect } = require('../../middlewares/auth.middleware');

const router = Router();

router.use(protect);

router.get('/', getJobs);
router.get('/:id', getJobById);

// Development-only seed endpoint
router.post('/dev-seed', devSeed);

module.exports = router;
