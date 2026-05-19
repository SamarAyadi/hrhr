const jwt = require('jsonwebtoken');
const env = require('../config/env');

const signToken = (payload) => {
  if (!env.JWT_SECRET) {
    const err = new Error('JWT_SECRET is not configured.');
    err.statusCode = 500;
    throw err;
  }
  return jwt.sign(payload, env.JWT_SECRET, {
    expiresIn: env.JWT_EXPIRES_IN || '7d',
  });
};

const verifyToken = (token) => {
  if (!env.JWT_SECRET) {
    const err = new Error('JWT_SECRET is not configured.');
    err.statusCode = 500;
    throw err;
  }
  return jwt.verify(token, env.JWT_SECRET);
};

module.exports = { signToken, verifyToken };
