const multer = require('multer');

const errorMiddleware = (err, req, res, next) => {
  if (err instanceof multer.MulterError) {
    if (err.code === 'LIMIT_FILE_SIZE') {
      return res.status(422).json({
        success: false,
        message: 'File too large. Maximum allowed size is 100MB.',
        data: null,
        error: null,
      });
    }
    return res.status(422).json({
      success: false,
      message: err.message,
      data: null,
      error: null,
    });
  }

  const statusCode = err.statusCode || 500;
  const message = err.message || 'Internal Server Error';

  res.status(statusCode).json({
    success: false,
    message,
    data: null,
    error:
      process.env.NODE_ENV === 'development'
        ? { name: err.name, stack: err.stack }
        : null,
  });
};

module.exports = errorMiddleware;
