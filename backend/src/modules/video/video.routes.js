const { Router } = require('express');
const { uploadVideo, getMyVideos, getVideoById, deleteVideo } = require('./video.controller');
const { protect, restrictTo } = require('../../middlewares/auth.middleware');
const upload = require('../../middlewares/upload.middleware');

const router = Router();

router.use(protect, restrictTo('employee'));

router.post('/', upload.single('video'), uploadVideo);
router.get('/me', getMyVideos);
router.get('/:id', getVideoById);
router.delete('/:id', deleteVideo);

module.exports = router;
