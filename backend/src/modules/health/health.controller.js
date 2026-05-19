const mongoose = require('mongoose');
const asyncHandler = require('../../utils/asyncHandler');
const { success } = require('../../utils/response');

const DB_STATES = {
  0: 'disconnected',
  1: 'connected',
  2: 'connecting',
  3: 'disconnecting',
};

const getHealth = asyncHandler(async (req, res) => {
  const readyState = mongoose.connection.readyState;
  const dbStatus = DB_STATES[readyState] || 'unknown';

  return success(res, {
    status: 'ok',
    environment: process.env.NODE_ENV,
    timestamp: new Date().toISOString(),
    uptime: Math.floor(process.uptime()),
    database: {
      status: dbStatus,
      readyState,
    },
  }, 'Server is healthy');
});

module.exports = { getHealth };
