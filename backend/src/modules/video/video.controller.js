const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const videoService = require('./video.service');
const { uploadVideoSchema } = require('./video.validator');

const parseSkills = (raw) => {
  if (!raw) return [];
  if (Array.isArray(raw)) return raw;
  try {
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return raw.split(',').map((s) => s.trim()).filter(Boolean);
  }
};

const uploadVideo = asyncHandler(async (req, res) => {
  if (!req.file) {
    return res.status(422).json({
      success: false,
      message: 'No video file provided. Use field name "video".',
      data: null,
      error: null,
    });
  }

  const body = {
    ...req.body,
    skills: parseSkills(req.body.skills),
  };

  const { error, value } = uploadVideoSchema.validate(body, { abortEarly: false });
  if (error) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed.',
      data: null,
      error: error.details.map((d) => d.message),
    });
  }

  const video = await videoService.uploadVideo(req.user._id, req.file, value);
  return success(res, video, 'Video uploaded successfully.', 201);
});

const getMyVideos = asyncHandler(async (req, res) => {
  const result = await videoService.getMyVideos(req.user._id, req.query);
  return success(res, result, 'Videos fetched successfully.');
});

const getVideoById = asyncHandler(async (req, res) => {
  const video = await videoService.getVideoById(req.params.id);
  return success(res, video, 'Video fetched successfully.');
});

const deleteVideo = asyncHandler(async (req, res) => {
  await videoService.deleteVideo(req.params.id, req.user._id);
  return success(res, null, 'Video deleted successfully.');
});

module.exports = { uploadVideo, getMyVideos, getVideoById, deleteVideo };
