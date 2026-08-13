const { RateLimitError } = require('../utils/errors');

/**
 * In-memory rate limiter
 * For production, use Redis or similar
 */
class RateLimiter {
  constructor(windowMs = 900000, maxRequests = 100) {
    this.windowMs = windowMs;
    this.maxRequests = maxRequests;
    this.requests = new Map();

    // Cleanup old entries periodically
    setInterval(() => this.cleanup(), this.windowMs);
  }

  /**
   * Check if request is allowed
   */
  isAllowed(key) {
    const now = Date.now();
    const windowStart = now - this.windowMs;

    if (!this.requests.has(key)) {
      this.requests.set(key, [now]);
      return true;
    }

    const timestamps = this.requests.get(key);

    // Remove old timestamps outside the window
    const filteredTimestamps = timestamps.filter((ts) => ts > windowStart);

    if (filteredTimestamps.length >= this.maxRequests) {
      return false;
    }

    filteredTimestamps.push(now);
    this.requests.set(key, filteredTimestamps);
    return true;
  }

  /**
   * Get request count for key
   */
  getCount(key) {
    if (!this.requests.has(key)) {
      return 0;
    }

    const now = Date.now();
    const windowStart = now - this.windowMs;
    const timestamps = this.requests.get(key);

    return timestamps.filter((ts) => ts > windowStart).length;
  }

  /**
   * Cleanup old entries
   */
  cleanup() {
    const now = Date.now();
    const windowStart = now - this.windowMs;

    for (const [key, timestamps] of this.requests.entries()) {
      const filtered = timestamps.filter((ts) => ts > windowStart);
      if (filtered.length === 0) {
        this.requests.delete(key);
      } else {
        this.requests.set(key, filtered);
      }
    }
  }

  /**
   * Reset for a key
   */
  reset(key) {
    this.requests.delete(key);
  }
}

// Rate limiters for different endpoints
const globalLimiter = new RateLimiter(
  parseInt(process.env.RATE_LIMIT_WINDOW_MS) || 900000,
  parseInt(process.env.RATE_LIMIT_MAX_REQUESTS) || 100
);

const loginLimiter = new RateLimiter(
  parseInt(process.env.LOGIN_RATE_LIMIT_WINDOW) || 900000,
  parseInt(process.env.LOGIN_RATE_LIMIT_MAX) || 5
);

/**
 * Global rate limit middleware
 */
const rateLimit = (limiter = globalLimiter) => {
  return (req, res, next) => {
    const key = req.ip || req.connection.remoteAddress;

    if (!limiter.isAllowed(key)) {
      const remaining = 0;
      const retryAfter = Math.ceil(limiter.windowMs / 1000);

      res.set('Retry-After', retryAfter);
      res.set('X-RateLimit-Limit', limiter.maxRequests);
      res.set('X-RateLimit-Remaining', remaining);

      return next(
        new RateLimitError(
          `Too many requests from this IP, please try again after ${retryAfter} seconds`
        )
      );
    }

    // Add rate limit info to response headers
    const count = limiter.getCount(key);
    res.set('X-RateLimit-Limit', limiter.maxRequests);
    res.set('X-RateLimit-Remaining', limiter.maxRequests - count);

    next();
  };
};

/**
 * Login rate limit middleware
 */
const loginRateLimit = rateLimit(loginLimiter);

/**
 * Reset rate limit for a key (useful after successful login)
 */
const resetRateLimit = (ip, limiter = globalLimiter) => {
  limiter.reset(ip);
};

module.exports = {
  RateLimiter,
  rateLimit,
  loginRateLimit,
  resetRateLimit,
  globalLimiter,
  loginLimiter,
};
