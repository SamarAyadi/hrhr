const cloudinary = require('../../config/cloudinary');
const Video = require('../../models/Video');
const { parsePagination } = require('../../utils/pagination');
const ApiQuery = require('../../utils/apiQuery');

const streamUpload = (buffer, options) =>
  new Promise((resolve, reject) => {
    const stream = cloudinary.uploader.upload_stream(options, (err, result) => {
      if (err) return reject(err);
      resolve(result);
    });
    stream.end(buffer);
  });

const uploadVideo = async (userId, file, data) => {
  const { title, description = '', skills = [], visibility = 'public' } = data;

  const cloudResult = await streamUpload(file.buffer, {
    resource_type: 'video',
    folder: 'hr-app/videos',
  });

  const thumbnailUrl = cloudinary.url(cloudResult.public_id, {
    resource_type: 'video',
    transformation: [{ fetch_format: 'jpg', start_offset: '0' }],
  });

  const video = await Video.create({
    owner: userId,
    title,
    description,
    videoUrl: cloudResult.secure_url,
    cloudinaryPublicId: cloudResult.public_id,
    thumbnailUrl,
    duration: Math.round(cloudResult.duration || 0),
    skills,
    visibility,
  });

  return video;
};

const ALLOWED_STATUSES = ['active', 'archived'];

const getMyVideos = async (userId, query = {}) => {
  const pagination = parsePagination(query, { limit: 10, sort: '-createdAt' });
  const { skip, limit, sort, buildMeta } = pagination;

  const status = ALLOWED_STATUSES.includes(query.status) ? query.status : 'active';
  const baseFilter = { owner: userId, status };

  const mongoQuery = new ApiQuery(Video.find(baseFilter), query)
    .search(['title', 'description'])
    .sort('-createdAt')
    .paginate({ skip, limit });

  // Apply sort from pagination (overrides ApiQuery default)
  mongoQuery.query = mongoQuery.query.sort(sort);

  const [items, totalItems] = await Promise.all([
    mongoQuery.exec(),
    Video.countDocuments(baseFilter),
  ]);

  return { items, pagination: buildMeta(totalItems) };
};

const getVideoById = async (videoId) => {
  const video = await Video.findById(videoId).populate('owner', 'fullName email avatar');

  if (!video || video.status === 'archived') {
    const err = new Error('Video not found.');
    err.statusCode = 404;
    throw err;
  }

  return video;
};

const deleteVideo = async (videoId, userId) => {
  const video = await Video.findById(videoId);

  if (!video || video.status === 'archived') {
    const err = new Error('Video not found.');
    err.statusCode = 404;
    throw err;
  }

  if (video.owner.toString() !== userId.toString()) {
    const err = new Error('Forbidden. You do not own this video.');
    err.statusCode = 403;
    throw err;
  }

  await cloudinary.uploader.destroy(video.cloudinaryPublicId, {
    resource_type: 'video',
  });

  await Video.deleteOne({ _id: videoId });
};

module.exports = { uploadVideo, getMyVideos, getVideoById, deleteVideo };
