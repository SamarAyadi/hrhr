const { Router } = require('express');
const healthRoutes = require('../modules/health/health.routes');
const authRoutes = require('../modules/auth/auth.routes');
const employeeRoutes = require('../modules/employee/employee.routes');
const videoRoutes = require('../modules/video/video.routes');
const feedRoutes = require('../modules/feed/feed.routes');
const jobRoutes = require('../modules/job/job.routes');
const applicationRoutes = require('../modules/application/application.routes');
const savedJobRoutes = require('../modules/savedJob/savedJob.routes');
const notificationRoutes = require('../modules/notification/notification.routes');
const companyRoutes = require('../modules/company/company.routes');
const companyJobRoutes = require('../modules/company/companyJob.routes');
const companyApplicationRoutes = require('../modules/company/companyApplication.routes');
const companyDashboardRoutes = require('../modules/company/companyDashboard.routes');

const router = Router();

router.use(healthRoutes);
router.use('/auth', authRoutes);
router.use('/employees', employeeRoutes);
router.use('/videos', videoRoutes);
router.use('/feed', feedRoutes);
router.use('/jobs', jobRoutes);
router.use('/applications', applicationRoutes);
router.use('/saved-jobs', savedJobRoutes);
router.use('/notifications', notificationRoutes);
router.use('/companies', companyRoutes);
router.use('/companies/jobs', companyJobRoutes);
router.use('/companies/applications', companyApplicationRoutes);
router.use('/companies/dashboard', companyDashboardRoutes);

module.exports = router;
