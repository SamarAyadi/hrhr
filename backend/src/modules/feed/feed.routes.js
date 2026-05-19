const { Router } = require('express');
const { getFeedVideos } = require('./feed.controller');
const { protect } = require('../../middlewares/auth.middleware');

const router = Router();

router.get('/videos', protect, getFeedVideos);

module.exports = router;
