const { formatErrorResponse, AppError } = require('../utils/errors');

/**
 * Global Error Handler Middleware
 * Handles all errors thrown in the application
 */
const errorHandler = (err, req, res, next) => {
  const response = formatErrorResponse(err);
  const statusCode = response.error.statusCode;

  // FIX (noisy logs): this used to console.error() every thrown error
  // unconditionally, including expected 4xx conditions like "No active
  // care plan found" (a normal state for a patient who simply doesn't
  // have one yet, handled gracefully by the client) - logged identically
  // to a genuine 500 crash. That made real server errors indistinguishable
  // from routine "not found" responses in the logs. Only 5xx (actual
  // server/DB failures) get the full error+stack treatment; 4xx client
  // errors get a short one-line note, useful for debugging without
  // reading like something broke.
  if (statusCode >= 500) {
    console.error('Error:', {
      message: err.message,
      stack: err.stack,
      url: req.originalUrl,
      method: req.method,
      userId: req.user?.userId,
      timestamp: new Date().toISOString(),
    });
  } else if (process.env.NODE_ENV !== 'production') {
    console.log(`[${statusCode}] ${req.method} ${req.originalUrl}: ${err.message}`);
  }

  // Set response headers
  res.status(statusCode);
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
