const { formatErrorResponse, AppError } = require('../utils/errors');

/**
 * Global Error Handler Middleware
 * Handles all errors thrown in the application
 */
const errorHandler = (err, req, res, next) => {
  // Log error details
  console.error('Error:', {
    message: err.message,
    stack: err.stack,
    url: req.originalUrl,
    method: req.method,
    userId: req.user?.userId,
    timestamp: new Date().toISOString(),
  });

  // Format error response
  const response = formatErrorResponse(err);

  // Set response headers
  res.status(response.error.statusCode);
  res.set('Content-Type', 'application/json');

  // Send response
  res.json(response);
};

/**
 * 404 Not Found Handler
 * Should be placed after all route handlers
 */
const notFoundHandler = (req, res) => {
  res.status(404).json({
    success: false,
    error: {
      code: 'NOT_FOUND',
      message: `Cannot ${req.method} ${req.originalUrl}`,
      statusCode: 404,
      timestamp: new Date().toISOString(),
    },
  });
};

module.exports = {
  errorHandler,
  notFoundHandler,
};
