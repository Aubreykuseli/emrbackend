/**
 * Custom Error Classes and Utilities
 * Provides standardized error handling across the API
 */

/**
 * Base Application Error
 */
class AppError extends Error {
  constructor(message, statusCode = 500, errorCode = 'INTERNAL_ERROR') {
    super(message);
    this.statusCode = statusCode;
    this.errorCode = errorCode;
    this.timestamp = new Date().toISOString();
    Error.captureStackTrace(this, this.constructor);
  }
}

/**
 * Validation Error (400)
 */
class ValidationError extends AppError {
  constructor(message, details = null) {
    super(message, 400, 'VALIDATION_ERROR');
    this.details = details;
  }
}

/**
 * Authentication Error (401)
 */
class AuthenticationError extends AppError {
  constructor(message = 'Authentication failed') {
    super(message, 401, 'AUTHENTICATION_ERROR');
  }
}

/**
 * Authorization Error (403)
 */
class AuthorizationError extends AppError {
  constructor(message = 'Insufficient permissions') {
    super(message, 403, 'AUTHORIZATION_ERROR');
  }
}

/**
 * Resource Not Found Error (404)
 */
class NotFoundError extends AppError {
  constructor(resource = 'Resource') {
    super(`${resource} not found`, 404, 'NOT_FOUND');
  }
}

/**
 * Conflict Error (409)
 */
class ConflictError extends AppError {
  constructor(message = 'Resource already exists') {
    super(message, 409, 'CONFLICT');
  }
}

/**
 * Rate Limit Error (429)
 */
class RateLimitError extends AppError {
  constructor(message = 'Too many requests') {
    super(message, 429, 'RATE_LIMIT_EXCEEDED');
  }
}

/**
 * Database Error (500)
 */
class DatabaseError extends AppError {
  constructor(message = 'Database operation failed', details = null) {
    super(message, 500, 'DATABASE_ERROR');
    this.details = details;
  }
}

/**
 * External Service Error (503)
 */
class ServiceUnavailableError extends AppError {
  constructor(service = 'External service') {
    super(`${service} is currently unavailable`, 503, 'SERVICE_UNAVAILABLE');
  }
}

/**
 * Wrap a raw Supabase/PostgREST error into an AppError carrying an actual
 * diagnostic message plus which query failed.
 *
 * FIX (opaque 500s on report/dashboard endpoints): supabase-js query
 * errors are a plain {message, details, hint, code} object — NOT an Error
 * instance, so they have no `.stack` at all. Several controllers
 * (dashboard.controller.js, audit.controller.js's getSystemOverview, both
 * of which fan out 15-40 parallel countRows/sumColumn/groupCount queries
 * via Promise.all) were doing `if (error) throw error;` and letting that
 * raw object propagate straight to the error handler.
 *
 * FIX (2): the first version of this helper still came back with
 * "Unknown database error" for countRows() specifically, on every retry.
 * Root cause, confirmed by reading postgrest-js's own processResponse():
 * countRows always issues a HEAD request (`{ count: 'exact', head: true
 * }`). Per HTTP semantics, a HEAD response body is ALWAYS empty — success
 * or failure — so on a non-2xx response postgrest-js does
 * `error = { message: res.text() }`, and that text is unconditionally ''
 * for a HEAD request. There was never going to be a message/details/hint
 * in there to fall back through, for this call shape specifically. What
 * postgrest-js does still expose, separately from `error`, is the raw
 * HTTP `status`/`statusText` off the same response — countRows just
 * wasn't reading them. That status code is the only real signal available
 * for a failed HEAD query, and it's diagnostic on its own (401/403 =
 * auth/grants, exactly the class of bug scripts/fix_table_permissions.sql
 * addresses; 404 = table/route genuinely doesn't exist; 5xx = server-side).
 */
const wrapSupabaseError = (error, context, meta = {}) => {
  const { status, statusText } = meta;
  const bodyDetail = error && (error.message || error.details || error.hint)
    || (error && error.code ? `Postgres error code ${error.code}` : null);

  let detail;
  if (bodyDetail) {
    detail = bodyDetail;
  } else if (status) {
    const statusHint = status === 401 || status === 403
      ? ' — likely a missing GRANT/RLS policy for this table+role; see scripts/fix_table_permissions.sql'
      : status === 404
        ? ' — table or route not found (check the table actually exists / spelling)'
        : '';
    detail = `HTTP ${status}${statusText ? ` ${statusText}` : ''} with no response body (this happens on HEAD/count queries — Postgres/PostgREST never send a body on a HEAD response, success or failure)${statusHint}`;
  } else {
    detail = 'Unknown database error (empty error from Supabase client, no HTTP status available either)';
  }

  return new DatabaseError(`${context}: ${detail}`, {
    code: error?.code,
    details: error?.details,
    hint: error?.hint,
    status,
    statusText,
  });
};

/**
 * Format error response
 */
const formatErrorResponse = (error) => {
  if (error instanceof AppError) {
    return {
      success: false,
      error: {
        code: error.errorCode,
        message: error.message,
        statusCode: error.statusCode,
        timestamp: error.timestamp,
        ...(error.details && { details: error.details }),
      },
    };
  }

  // Handle unexpected errors
  console.error('Unexpected error:', error);
  return {
    success: false,
    error: {
      code: 'INTERNAL_ERROR',
      message: process.env.NODE_ENV === 'production'
        ? 'An unexpected error occurred'
        : error.message,
      statusCode: 500,
      timestamp: new Date().toISOString(),
    },
  };
};

/**
 * Handle async route errors
 */
const asyncHandler = (fn) => (req, res, next) => {
  Promise.resolve(fn(req, res, next)).catch(next);
};

module.exports = {
  AppError,
  ValidationError,
  AuthenticationError,
  AuthorizationError,
  NotFoundError,
  ConflictError,
  RateLimitError,
  DatabaseError,
  ServiceUnavailableError,
  wrapSupabaseError,
  formatErrorResponse,
  asyncHandler,
};
