const express = require('express');
const router = express.Router();
const multer = require('multer');
const cloudinary = require('../config/cloudinary');

// Setup multer untuk menerima file upload
const storage = multer.memoryStorage();
const upload = multer({ 
  storage: storage,
  limits: {
    fileSize: 5 * 1024 * 1024 // Max 5MB
  }
});

// POST /api/upload - Upload image ke Cloudinary
router.post('/', upload.single('image'), async (req, res) => {
  try {
    console.log('Upload request received');
    
    if (!req.file) {
      console.log('No file uploaded');
      return res.status(400).json({ success: false, error: 'Tidak ada file yang diupload' });
    }

    console.log('File details:', {
      originalname: req.file.originalname,
      mimetype: req.file.mimetype,
      size: req.file.size
    });

    // Convert buffer to base64
    const b64 = Buffer.from(req.file.buffer).toString('base64');
    const dataURI = `data:${req.file.mimetype};base64,${b64}`;

    // Upload ke Cloudinary menggunakan base64
    const result = await cloudinary.uploader.upload(dataURI, {
      folder: 'preloved_hub',
      resource_type: 'auto',
      public_id: `product_${Date.now()}`,
      overwrite: true,
      invalidate: true
    });

    console.log('Upload success:', result.secure_url);
    
    // Return URL with transformation for better compatibility
    const transformedUrl = result.secure_url.replace('/upload/', '/upload/f_auto,q_auto/');
    
    res.json({
      success: true,
      url: transformedUrl,
      originalUrl: result.secure_url,
      public_id: result.public_id
    });

  } catch (error) {
    console.error('Upload error:', error);
    res.status(500).json({ 
      success: false, 
      error: 'Terjadi kesalahan saat upload gambar',
      details: error.message 
    });
  }
});

module.exports = router;
