const mongoose = require('mongoose');
const env = require('./env');

mongoose.connection.on('connected', () => {
  console.log(`[MongoDB] Connected to: ${mongoose.connection.host}`);
});

mongoose.connection.on('error', (err) => {
  console.error(`[MongoDB] Connection error: ${err.message}`);
});

mongoose.connection.on('disconnected', () => {
  console.warn('[MongoDB] Disconnected.');
});

process.on('SIGINT', async () => {
  await mongoose.connection.close();
  console.log('[MongoDB] Connection closed due to app termination.');
  process.exit(0);
});

const connectDB = async () => {
  if (!env.MONGODB_URI) {
    console.warn('[MongoDB] Skipping connection — MONGODB_URI not set.');
    return;
  }

  try {
    await mongoose.connect(env.MONGODB_URI, {
      serverSelectionTimeoutMS: 5000,
    });
  } catch (err) {
    console.error(`[MongoDB] Initial connection failed: ${err.message}`);
    if (env.NODE_ENV === 'production') {
      process.exit(1);
    }
  }
};

module.exports = connectDB;
