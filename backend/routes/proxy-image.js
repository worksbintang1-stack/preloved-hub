const express = require('express');
const router = express.Router();
const https = require('https');

// GET /api/proxy-image - Proxy image dari Cloudinary untuk bypass CORS
router.get('/', (req, res) => {
  const imageUrl = req.query.url;
  if (typeof imageUrl !== 'string') {
    return res.status(400).json({ error: 'URL parameter required' });
  }

  let parsedUrl;
  try {
    parsedUrl = new URL(imageUrl);
  } catch {
    return res.status(400).json({ error: 'Invalid image URL' });
  }

  if (
    parsedUrl.protocol !== 'https:' ||
    !(parsedUrl.hostname === 'cloudinary.com' ||
      parsedUrl.hostname.endsWith('.cloudinary.com'))
  ) {
    return res.status(400).json({ error: 'Only Cloudinary image URLs are supported' });
  }

  const imageRequest = https.get(parsedUrl, (imageResponse) => {
    if (imageResponse.statusCode !== 200) {
      imageResponse.resume();
      return res.status(imageResponse.statusCode || 502).send('Image not found');
    }

    const contentType = imageResponse.headers['content-type'] || '';
    if (!contentType.startsWith('image/')) {
      imageResponse.resume();
      return res.status(502).send('Cloudinary returned a non-image response');
    }

    res.setHeader('Content-Type', contentType);
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Cache-Control', 'public, max-age=86400');
    imageResponse.pipe(res);
  });

  imageRequest.setTimeout(15000, () => {
    imageRequest.destroy(new Error('Cloudinary image request timed out'));
  });
  imageRequest.on('error', (error) => {
    console.error('Proxy error:', error.message);
    if (!res.headersSent) {
      res.status(502).send('Failed to fetch image from Cloudinary');
    }
  });
});

module.exports = router;
