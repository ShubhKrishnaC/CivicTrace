const path = require('path');
const cloudinary = require('cloudinary').v2;

const uploadDir = path.resolve(__dirname, '../../../uploads');

function logReconciliationWarning(event) {
  console.warn(JSON.stringify({
    level: 'warn',
    event
  }));
}

function getCloudinaryConfig() {
  const config = {
    cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
    api_key: process.env.CLOUDINARY_API_KEY,
    api_secret: process.env.CLOUDINARY_API_SECRET,
    secure: true
  };
  if (!config.cloud_name || !config.api_key || !config.api_secret) {
    const err = new Error('Cloudinary storage is not configured');
    err.code = 'CLOUDINARY_CONFIG_MISSING';
    throw err;
  }
  return config;
}

async function save(buffer, filename) {
  cloudinary.config(getCloudinaryConfig());
  const publicId = path.parse(filename).name;
  const result = await new Promise((resolve, reject) => {
    const stream = cloudinary.uploader.upload_stream(
      { folder: 'civictrace', public_id: publicId, resource_type: 'image' },
      (error, uploaded) => {
        if (error) {
          const err = new Error('Cloudinary image upload failed');
          err.code = 'CLOUDINARY_UPLOAD_FAILED';
          reject(err);
          return;
        }
        resolve(uploaded);
      }
    );
    stream.end(buffer);
  });

  if (!result?.secure_url || !result?.public_id) {
    if (result?.public_id) {
      try {
        await remove(result.public_id);
      } catch {
        logReconciliationWarning('cloudinary_incomplete_upload_cleanup_failed');
      }
    } else {
      logReconciliationWarning('cloudinary_incomplete_upload_requires_reconciliation');
    }
    const err = new Error('Cloudinary returned an incomplete upload result');
    err.code = 'CLOUDINARY_UPLOAD_FAILED';
    throw err;
  }
  return { url: result.secure_url, publicId: result.public_id };
}

async function remove(publicId) {
  cloudinary.config(getCloudinaryConfig());
  let result;
  try {
    result = await cloudinary.uploader.destroy(publicId, {
      resource_type: 'image',
      invalidate: true
    });
  } catch {
    const err = new Error('Cloudinary image deletion failed');
    err.code = 'CLOUDINARY_DELETE_FAILED';
    throw err;
  }
  if (!['ok', 'not found'].includes(result?.result)) {
    const err = new Error('Cloudinary image deletion failed');
    err.code = 'CLOUDINARY_DELETE_FAILED';
    throw err;
  }
}

async function removeMany(assets) {
  const results = await Promise.allSettled(
    assets.map(asset => remove(asset.publicId))
  );
  for (const result of results) {
    if (result.status === 'rejected') {
      console.error(JSON.stringify({
        level: 'error',
        event: 'cloudinary_asset_cleanup_failed',
        code: result.reason?.code === 'CLOUDINARY_DELETE_FAILED'
          ? result.reason.code
          : undefined
      }));
    }
  }
}

module.exports = { save, remove, removeMany, uploadDir };
