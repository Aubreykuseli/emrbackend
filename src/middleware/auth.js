const { verifyAccessToken, extractToken } = require('../utils/jwt');
const { AuthenticationError, AuthorizationError } = require('../utils/errors');
const { ROLE_HIERARCHY } = require('../utils/constants');

/**
 * Authentication Middleware
 * Verifies JWT token and attaches user context to request
 */
const authenticate = (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    const token = extractToken(authHeader);

    if (!token) {
      throw new AuthenticationError('Missing authentication token');
    }

    const decoded = verifyAccessToken(token);

    req.user = {
      userId: decoded.userId,
      email: decoded.email,
      role: decoded.role,
      departmentId: decoded.departmentId,
      token, // Store token for refresh validation
    };

    next();
  } catch (error) {
    next(error);
  }
};

/**
 * Role-based Authorization Middleware
 * Verifies user has required role
 */
const authorize = (...allowedRoles) => {
  return (req, res, next) => {
    if (!req.user) {
      return next(new AuthenticationError('User not authenticated'));
    }

    if (!allowedRoles.includes(req.user.role)) {
      return next(
        new AuthorizationError(
          `This action requires one of the following roles: ${allowedRoles.join(', ')}`
        )
      );
    }

    next();
  };
};

/**
 * Hierarchy-based Authorization
 * Verifies user has sufficient role level
 */
const authorizeByHierarchy = (minLevel) => {
  return (req, res, next) => {
    if (!req.user) {
      return next(new AuthenticationError('User not authenticated'));
    }

    const userLevel = ROLE_HIERARCHY[req.user.role] || 0;

    if (userLevel < minLevel) {
      return next(
        new AuthorizationError('Insufficient permissions for this action')
      );
    }

    next();
  };
};

/**
 * Optional Authentication Middleware
 * Attempts to authenticate but doesn't fail if token missing
 */
const optionalAuth = (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    const token = extractToken(authHeader);

    if (token) {
      const decoded = verifyAccessToken(token);
      req.user = {
        userId: decoded.userId,
        email: decoded.email,
        role: decoded.role,
        departmentId: decoded.departmentId,
        token,
      };
    }
  } catch (error) {
    // Silently fail - user will be null
    console.warn('Optional auth failed:', error.message);
  }

  next();
};

/**
 * Route-level guard for "edit your own record, or be an admin" endpoints.
 * FIX (RBAC audit): PUT /api/admin/users/:id previously had `authenticate`
 * only at the route layer and relied entirely on a hand-rolled check
 * inside the controller. That check happened to be correct, but it meant
 * the route's actual access policy was invisible from routes.js (unlike
 * every other admin.routes.js endpoint) and one controller refactor away
 * from silently becoming "any authenticated user can edit any user".
 * This puts an equivalent, explicit check back at the route layer as
 * defense-in-depth; the controller keeps its own check too.
 *
 * Usage: authorizeSelfOrRoles('id', [USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN])
 */
const authorizeSelfOrRoles = (paramField, allowedRoles) => {
  return (req, res, next) => {
    if (!req.user) {
      return next(new AuthenticationError('User not authenticated'));
    }

    const targetId = req.params[paramField];
    const isSelf = targetId === req.user.userId;
    const isAllowedRole = allowedRoles.includes(req.user.role);

    if (!isSelf && !isAllowedRole) {
      return next(
        new AuthorizationError(
          `This action requires editing your own profile or one of the following roles: ${allowedRoles.join(', ')}`
        )
      );
    }

    next();
  };
};

/**
 * Verify user owns the requested resource
 * Usage: verifyResourceOwnership('patientId')
 */
const verifyResourceOwnership = (resourceOwnerField) => {
  return (req, res, next) => {
    if (!req.user) {
      return next(new AuthenticationError('User not authenticated'));
    }

    const resourceOwnerId = req.params[resourceOwnerField];

    if (resourceOwnerId !== req.user.userId) {
      // Super admins can bypass this check
      if (req.user.role !== 'super_admin' && req.user.role !== 'system_admin') {
        return next(
          new AuthorizationError('You do not have access to this resource')
        );
      }
    }

    next();
  };
};

/**
 * Verify user has department access
 * Admins can access all departments
 */
const verifyDepartmentAccess = (req, res, next) => {
  if (!req.user) {
    return next(new AuthenticationError('User not authenticated'));
  }

  const requestedDeptId = req.params.departmentId || req.body?.departmentId;

  if (requestedDeptId && req.user.departmentId) {
    const isAdmin = ['super_admin', 'system_admin', 'medical_director'].includes(
      req.user.role
    );
    const isDataManager = req.user.role === 'data_manager';

    if (!isAdmin && !isDataManager && requestedDeptId !== req.user.departmentId) {
      return next(
        new AuthorizationError('You do not have access to this department')
      );
    }
  }

  next();
};

module.exports = {
  authenticate,
  // Allows authentication via Authorization header or `authToken`/`token` query param
  authenticateFromQueryOrHeader: (req, res, next) => {
    try {
      let authHeader = req.headers.authorization;
      let token = extractToken(authHeader);

      if (!token) {
        token = req.query?.authToken || req.query?.token;
      }

      if (!token) {
        throw new AuthenticationError('Missing authentication token');
      }

      const decoded = verifyAccessToken(token);

      req.user = {
        userId: decoded.userId,
        email: decoded.email,
        role: decoded.role,
        departmentId: decoded.departmentId,
        token,
      };

      next();
    } catch (error) {
      next(error);
    }
  },
  authorize,
  authorizeSelfOrRoles,
  authorizeByHierarchy,
  optionalAuth,
  verifyResourceOwnership,
  verifyDepartmentAccess,
};
