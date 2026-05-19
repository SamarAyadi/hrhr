require('dotenv').config();

const env = {
  NODE_ENV: process.env.NODE_ENV || 'development',
  PORT: parseInt(process.env.PORT, 10) || 8080,
  MONGODB_URI: process.env.MONGODB_URI || null,
  JWT_SECRET: process.env.JWT_SECRET || null,
  JWT_EXPIRES_IN: process.env.JWT_EXPIRES_IN || '7d',
  CLOUDINARY_CLOUD_NAME: process.env.CLOUDINARY_CLOUD_NAME || null,
  CLOUDINARY_API_KEY: process.env.CLOUDINARY_API_KEY || null,
  CLOUDINARY_API_SECRET: process.env.CLOUDINARY_API_SECRET || null,
};

if (!env.MONGODB_URI) {
  if (env.NODE_ENV === 'production') {
    console.error('FATAL: MONGODB_URI environment variable is required in production.');
    process.exit(1);
  } else {
    console.warn('WARNING: MONGODB_URI not set. Running in disconnected mode.');
  }
}

if (!env.JWT_SECRET) {
  if (env.NODE_ENV === 'production') {
    console.error('FATAL: JWT_SECRET environment variable is required in production.');
    process.exit(1);
  } else {
    console.warn('WARNING: JWT_SECRET not set. Auth endpoints will not function.');
  }
}

module.exports = env;
