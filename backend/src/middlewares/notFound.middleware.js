const notFoundMiddleware = (req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found.',
    data: null,
    error: null,
  });
};

module.exports = notFoundMiddleware;
