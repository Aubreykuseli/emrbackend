const { v4: uuidv4 } = require('uuid');

/**
 * Audit Context Middleware
 * Captures request context for audit logging
 */
const auditContext = (req, res, next) => {
  // Generate unique request ID
  req.auditId = uuidv4();

  // Capture request metadata
  req.auditContext = {
    requestId: req.auditId,
    timestamp: new Date().toISOString(),
    method: req.method,
    path: req.path,
    ip: req.ip || req.connection.remoteAddress,
    userAgent: req.headers['user-agent'],
    userId: req.user?.userId || null,
    email: req.user?.email || null,
    role: req.user?.role || null,
    departmentId: req.user?.departmentId || null,
  };

  // Add audit logging utility to response
  res.audit = (action, tableName, recordId, oldData = null, newData = null) => {
    return {
      ...req.auditContext,
      action,
      table: tableName,
      recordId,
      oldData,
      newData,
    };
  };

  next();
};

module.exports = {
  auditContext,
};
