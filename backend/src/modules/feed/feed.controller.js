const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');
const feedService = require('./feed.service');

const getFeedVideos = asyncHandler(async (req, res) => {
  const result = await feedService.getFeedVideos(req.query);
  return success(res, result, 'Feed videos fetched successfully.');
});

module.exports = { getFeedVideos };
