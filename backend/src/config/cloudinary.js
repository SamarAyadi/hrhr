const cloudinary = require('cloudinary').v2;
const env = require('./env');

if (!env.CLOUDINARY_CLOUD_NAME || !env.CLOUDINARY_API_KEY || !env.CLOUDINARY_API_SECRET) {
  if (env.NODE_ENV === 'production') {
    console.error('FATAL: Cloudinary credentials are required in production.');
    process.exit(1);
  } else {
    console.warn('WARNING: Cloudinary credentials not set. Video upload will not function.');
  }
} else {
  cloudinary.config({
    cloud_name: env.CLOUDINARY_CLOUD_NAME,
    api_key: env.CLOUDINARY_API_KEY,
    api_secret: env.CLOUDINARY_API_SECRET,
  });
  console.log('[Cloudinary] Configured successfully.');
}

module.exports = cloudinary;
