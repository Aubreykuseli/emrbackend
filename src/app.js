const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const path = require('path');
const { v4: uuidv4 } = require('uuid');

const { errorHandler, notFoundHandler } = require('./middleware/errorHandler');
const { auditContext } = require('./middleware/auditContext');
const { rateLimit } = require('./middleware/rateLimiter');

// Routes
const authRoutes = require('./routes/auth.routes');
const patientRoutes = require('./routes/patients.routes');
const encounterRoutes = require('./routes/encounters.routes');
const clinicalNotesRoutes = require('./routes/clinical-notes.routes');
const vitalsRoutes = require('./routes/vitals.routes');
const labRoutes = require('./routes/lab.routes');
const prescriptionsRoutes = require('./routes/prescriptions.routes');
const admissionsRoutes = require('./routes/admissions.routes');
const imagingRoutes = require('./routes/imaging.routes');
const appointmentRoutes = require('./routes/appointments.routes');
const billingRoutes = require('./routes/billing.routes');
const emergencyRoutes = require('./routes/emergency.routes');
const theatreRoutes = require('./routes/theatre.routes');
const adminRoutes = require('./routes/admin.routes');
const auditRoutes = require('./routes/audit.routes');
const incidentsRoutes = require('./routes/incidents.routes');
const pharmacyRoutes = require('./routes/pharmacy.routes');
const interopRoutes = require('./routes/interop.routes');
const queueRoutes = require('./routes/queue.routes');
const dialysisRoutes = require('./routes/dialysis.routes');
const icuRoutes = require('./routes/icu.routes');
const nursingRoutes = require('./routes/nursing.routes');
const lookupsRoutes = require('./routes/lookups.routes');
const notificationsRoutes = require('./routes/notifications.routes');
const messagesRoutes = require('./routes/messages.routes');

/**
 * Express Application Setup
 * Industry-grade security and middleware configuration
 */

const app = express();

// ============================================================
// SECURITY MIDDLEWARE
// ============================================================

/**
 * Helmet - Set security HTTP headers
 */
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      styleSrc: ["'self'", "'unsafe-inline'"],
      scriptSrc: ["'self'"],
      imgSrc: ["'self'", 'data:', 'https:'],
    },
  },
  hsts: {
    maxAge: 31536000, // 1 year
    includeSubDomains: true,
    preload: true,
  },
  frameguard: {
    action: 'deny',
  },
  noSniff: true,
  xssFilter: true,
  referrerPolicy: {
    policy: 'strict-origin-when-cross-origin',
  },
}));

/**
 * CORS - Cross-Origin Resource Sharing
 */
const corsOptions = {
  origin: (origin, callback) => {
    // Allow requests with no origin (mobile apps, curl, Postman)
    if (!origin) return callback(null, true);
    // Allow any localhost port (Flutter web dev on any port)
    if (/^http:\/\/localhost(:\d+)?$/.test(origin)) return callback(null, true);
    // Allow configured origins from env
    const allowed = (process.env.CORS_ORIGIN || '').split(',').map(s => s.trim()).filter(Boolean);
    if (allowed.includes(origin)) return callback(null, true);
    callback(new Error(`CORS: origin ${origin} not allowed`));
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Request-ID'],
  exposedHeaders: ['X-Request-ID', 'X-RateLimit-Limit', 'X-RateLimit-Remaining', 'Retry-After'],
  exposedHeaders: ['X-Request-ID', 'X-RateLimit-Limit', 'X-RateLimit-Remaining', 'Retry-After', 'Content-Disposition'],
  maxAge: 86400, // 24 hours
};

app.use(cors(corsOptions));

/**
 * Body Parser
 */
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ limit: '50mb', extended: true }));

// Note: local /uploads folder removed — Vercel's filesystem is read-only,
// so this crashed every request. Photo uploads now go to Supabase Storage
// (see patients.controller.js / auth.controller.js), which returns a
// public URL directly — no local static serving needed.

/**
 * Request ID Middleware
 * Generates unique ID for each request for tracing
 */
app.use((req, res, next) => {
  req.id = req.headers['x-request-id'] || uuidv4();
  res.set('X-Request-ID', req.id);
  next();
});

/**
 * Request Logging
 */
if (process.env.ENABLE_REQUEST_LOGGING === 'true') {
  app.use(morgan(':id :method :url :status :res[content-length] - :response-time ms'));
}

/**
 * Rate Limiting - Global
 * 100 requests per 15 minutes per IP
 */
app.use(rateLimit());

/**
 * Audit Context
 * Captures request metadata for audit logging
 */
app.use(auditContext);

/**
 * Request Validation Headers
 */
app.use((req, res, next) => {
  // Prevent caching of sensitive data
  res.set('Cache-Control', 'private, no-cache, no-store, must-revalidate');
  res.set('Pragma', 'no-cache');
  res.set('Expires', '0');

  // Prevent MIME type sniffing
  res.set('X-Content-Type-Options', 'nosniff');

  // Prevent clickjacking
  res.set('X-Frame-Options', 'DENY');

  // Prevent XSS
  res.set('X-XSS-Protection', '1; mode=block');

  next();
});

// ============================================================
// ROUTES
// ============================================================

/**
 * Health Check Endpoint
 */
app.get('/health', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'EMR API is running',
    timestamp: new Date().toISOString(),
    version: '1.0.0',
  });
});

/**
 * API v1 Routes
 */
app.use('/api/auth', authRoutes);
app.use('/api/patients', patientRoutes);
app.use('/api/encounters', encounterRoutes);
app.use('/api/clinical-notes', clinicalNotesRoutes);
app.use('/api/vitals', vitalsRoutes);
app.use('/api/lab', labRoutes);
app.use('/api/prescriptions', prescriptionsRoutes);
app.use('/api/pharmacy', pharmacyRoutes);
app.use('/api/admissions', admissionsRoutes);
app.use('/api/imaging', imagingRoutes);
app.use('/api/appointments', appointmentRoutes);
app.use('/api/queue', queueRoutes);
app.use('/api/billing', billingRoutes);
app.use('/api/emergency', emergencyRoutes);
app.use('/api/theatre', theatreRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/audit', auditRoutes);
app.use('/api/incidents', incidentsRoutes);
app.use('/api/interop', interopRoutes);
app.use('/api/dialysis', dialysisRoutes);
app.use('/api/icu', icuRoutes);
app.use('/api/nursing', nursingRoutes);
app.use('/api/lookups', lookupsRoutes);
app.use('/api/notifications', notificationsRoutes);
app.use('/api/messages', messagesRoutes);

// ============================================================
// ERROR HANDLING
// ============================================================

/**
 * 404 Not Found Handler
 */
app.use(notFoundHandler);

/**
 * Global Error Handler
 * Should be the last middleware
 */
app.use(errorHandler);

/**
 * Graceful Shutdown
 */
process.on('SIGTERM', () => {
  console.log('SIGTERM received: closing gracefully');
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('SIGINT received: closing gracefully');
  process.exit(0);
});

module.exports = app;
