function getAllowedOrigins(env = process.env) {
  return new Set(
    (env.FRONTEND_ORIGIN || 'http://localhost:5173')
      .split(',')
      .map(origin => origin.trim())
      .filter(Boolean)
  );
}

function originGuard(req, res, next) {
  if (!['POST', 'PUT', 'PATCH', 'DELETE'].includes(req.method)) return next();
  const allowed = getAllowedOrigins();
  const origin = req.get('origin');
  if (!origin) {
    return res.status(403).json({ success: false, error: { code: 'INVALID_ORIGIN', message: 'Request origin is required' } });
  }
  if (!allowed.has(origin)) {
    return res.status(403).json({ success: false, error: { code: 'INVALID_ORIGIN', message: 'Request origin is not allowed' } });
  }
  next();
}

module.exports = originGuard;
module.exports.getAllowedOrigins = getAllowedOrigins;
