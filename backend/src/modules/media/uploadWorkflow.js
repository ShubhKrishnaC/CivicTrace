const { processImage } = require('./upload');
const storage = require('./storage');

async function uploadAndPersist(files, persist) {
  const assets = [];
  try {
    for (const file of files) {
      const image = await processImage(file.buffer);
      assets.push(await storage.save(image.processed, image.filename));
    }
    return await persist(assets);
  } catch (error) {
    if (!error.mediaPersisted) {
      await storage.removeMany(assets);
    }
    throw error;
  }
}

module.exports = { uploadAndPersist };
