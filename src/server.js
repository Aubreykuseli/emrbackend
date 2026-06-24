require('dotenv').config();
const app = require('./app');

/**
 * Server Setup and Startup
 */

const PORT = process.env.PORT || 3000;
const NODE_ENV = process.env.NODE_ENV || 'development';

let server;

/**
 * Start Server
 */
const startServer = () => {
  server = app.listen(PORT, () => {
    console.log(`
╔════════════════════════════════════════════════════════════╗
║     MUST EMR - EMR API                      ║
║     Environment: ${NODE_ENV.padEnd(45)} ║
║     Port: ${PORT.toString().padEnd(49)} ║
║     URL: http://localhost:${PORT}${' '.repeat(31 - PORT.toString().length)} ║
╚════════════════════════════════════════════════════════════╝

✓ Server started successfully
✓ Health check: http://localhost:${PORT}/health
✓ Auth endpoints: http://localhost:${PORT}/api/auth
✓ Patient endpoints: http://localhost:${PORT}/api/patients
    `);
  });

  // Handle server errors
  server.on('error', (error) => {
    if (error.code === 'EADDRINUSE') {
      console.error(`\n✗ Port ${PORT} is already in use`);
      console.error('Try:');
      console.error(`  - Change PORT in .env file`);
      console.error(`  - Kill process using port ${PORT}`);
    } else {
      console.error('Server error:', error);
    }
    process.exit(1);
  });

  // Graceful shutdown
  process.on('SIGTERM', () => {
    console.log('\n\n✓ SIGTERM received: shutting down gracefully...');
    shutdownServer();
  });

  process.on('SIGINT', () => {
    console.log('\n\n✓ SIGINT received: shutting down gracefully...');
    shutdownServer();
  });
};

/**
 * Shutdown Server Gracefully
 */
const shutdownServer = () => {
  if (server) {
    server.close(() => {
      console.log('✓ Server closed');
      console.log('✓ Goodbye!\n');
      process.exit(0);
    });

    // Force shutdown after 10 seconds
    setTimeout(() => {
      console.error('✗ Forced shutdown after timeout');
      process.exit(1);
    }, 10000);
  } else {
    process.exit(0);
  }
};

/**
 * Handle Uncaught Exceptions
 */
process.on('uncaughtException', (error) => {
  console.error('✗ Uncaught Exception:', error);
  process.exit(1);
});

/**
 * Handle Unhandled Rejections
 */
process.on('unhandledRejection', (reason, promise) => {
  console.error('✗ Unhandled Rejection at:', promise, 'reason:', reason);
  process.exit(1);
});

// Start the server
startServer();

module.exports = { startServer, shutdownServer };
