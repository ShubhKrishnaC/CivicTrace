require('./config/env');
const { randomUUID } = require('crypto');
const express = require('express');
const session = require('express-session');
const MySQLStore = require('express-mysql-session')(session);
const mysql = require('mysql2/promise');
const helmet = require('helmet');
const cookieParser = require('cookie-parser');
const cors = require('cors');
const apiRoutes = require('./routes');
const { getBaseMysqlConfig } = require('./config/mysql');
const originGuard = require('./middleware/origin');
const { getAllowedOrigins } = originGuard;
const { notFound, errorHandler } = require('./middleware/error');
const storage = require('./modules/media/storage');

const SESSION_CLEANUP_INTERVAL_MS = 15 * 60 * 1000;

const app = express();
app.set('trust proxy', 1);
app.disable('x-powered-by');
app.use(helmet({ crossOriginResourcePolicy: { policy: 'cross-origin' } }));
app.use(cors({
  credentials: true,
  origin(origin, callback) {
    callback(null, !origin || getAllowedOrigins().has(origin));
  }
}));
app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());
app.use((req, res, next) => {
  req.requestId = randomUUID();
  res.setHeader('X-Request-Id', req.requestId);
  next();
});
app.use(originGuard);

if (!process.env.SESSION_SECRET) {
  throw new Error('SESSION_SECRET is required');
}

function buildSessionStoreConfig(env = process.env) {
  return {
    ...getBaseMysqlConfig(env),
    createDatabaseTable: true,
    clearExpired: false,
    expiration: 24 * 60 * 60 * 1000
  };
}

function scheduleSessionCleanup(store, intervalMs = SESSION_CLEANUP_INTERVAL_MS) {
  const timer = setInterval(() => {
    store.clearExpiredSessions().catch(error => {
      console.error(JSON.stringify({
        level: 'warn',
        event: 'session_expiration_cleanup_failed',
        code: typeof error.code === 'string' && /^[A-Za-z0-9_]+$/.test(error.code)
          ? error.code
          : undefined,
        errno: Number.isInteger(error.errno) ? error.errno : undefined
      }));
    });
  }, intervalMs);
  timer.unref();
  return timer;
}

function createSessionStore(env = process.env) {
  const sessionPool = mysql.createPool({
    ...getBaseMysqlConfig(env),
    waitForConnections: true,
    connectionLimit: 5,
    maxIdle: 2,
    idleTimeout: 60_000
  });
  const store = new MySQLStore(buildSessionStoreConfig(env), sessionPool);
  let cleanupPromise = null;
  let isClosing = false;
  const cleanupTimer = scheduleSessionCleanup({
    clearExpiredSessions() {
      if (isClosing) return Promise.resolve();
      if (cleanupPromise) return cleanupPromise;
      cleanupPromise = Promise.resolve()
        .then(() => store.clearExpiredSessions())
        .catch(error => {
          console.error(JSON.stringify({
            level: 'warn',
            event: 'session_expiration_cleanup_failed',
            code: typeof error.code === 'string' && /^[A-Za-z0-9_]+$/.test(error.code)
              ? error.code
              : undefined,
            errno: Number.isInteger(error.errno) ? error.errno : undefined
          }));
        })
        .finally(() => {
          cleanupPromise = null;
        });
      return cleanupPromise;
    }
  });
  const closeStore = store.close.bind(store);
  let closePromise;

  store.close = () => {
    if (!closePromise) {
      isClosing = true;
      clearInterval(cleanupTimer);
      closePromise = (async () => {
        if (cleanupPromise) await cleanupPromise;
        try {
          await closeStore();
        } finally {
          await sessionPool.end();
        }
      })();
    }
    return closePromise;
  };

  return store;
}

const sessionStore = createSessionStore();

app.use(session({
  name: 'civictrace.sid',
  secret: process.env.SESSION_SECRET,
  store: sessionStore,
  resave: false,
  saveUninitialized: false,
  cookie: {
    httpOnly: true,
    sameSite: process.env.NODE_ENV === 'production' ? 'none' : 'lax',
    secure: process.env.NODE_ENV === 'production',
    maxAge: 24 * 60 * 60 * 1000
  }
}));

app.use('/api/media', express.static(storage.uploadDir, { fallthrough: false }));
app.use('/api', apiRoutes);
app.use(notFound);
app.use(errorHandler);

app.buildSessionStoreConfig = buildSessionStoreConfig;
app.createSessionStore = createSessionStore;
app.scheduleSessionCleanup = scheduleSessionCleanup;
app.sessionStoreReady = () => sessionStore.onReady();
app.closeSessionStore = () => sessionStore.close();

module.exports = app;
