const db = require('../config/database');
const bcrypt = require('bcryptjs');

// Get current user profile
const getProfile = async (req, res) => {
  try {
    const userId = req.user.userId;

    const [users] = await db.query(
      'SELECT id, name, email, role FROM users WHERE id = ?',
      [userId]
    );

    if (users.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'User tidak ditemukan' 
      });
    }

    res.json({ 
      success: true, 
      data: users[0] 
    });

  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengambil profil' 
    });
  }
};

// Update current user profile
const updateProfile = async (req, res) => {
  try {
    const userId = req.user.userId;
    const { name, email, password } = req.body;

    // Check if user exists
    const [existingUser] = await db.query(
      'SELECT * FROM users WHERE id = ?',
      [userId]
    );

    if (existingUser.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'User tidak ditemukan' 
      });
    }

    // Check if email is already used by another user
    if (email && email !== existingUser[0].email) {
      const [emailCheck] = await db.query(
        'SELECT id FROM users WHERE email = ? AND id != ?',
        [email, userId]
      );

      if (emailCheck.length > 0) {
        return res.status(400).json({ 
          success: false, 
          message: 'Email sudah digunakan' 
        });
      }
    }

    // Prepare update data
    let updateData = {
      name: name || existingUser[0].name,
      email: email || existingUser[0].email,
      password: existingUser[0].password
    };

    // Hash new password if provided
    if (password) {
      updateData.password = await bcrypt.hash(password, 10);
    }

    // Update user
    await db.query(
      'UPDATE users SET name = ?, email = ?, password = ? WHERE id = ?',
      [updateData.name, updateData.email, updateData.password, userId]
    );

    res.json({ 
      success: true, 
      message: 'Profil berhasil diupdate',
      data: {
        id: userId,
        name: updateData.name,
        email: updateData.email,
        role: existingUser[0].role
      }
    });

  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengupdate profil' 
    });
  }
};

// Get all users (Admin only)
const getAllUsers = async (req, res) => {
  try {
    const [users] = await db.query(
      'SELECT id, name, email, role FROM users'
    );

    res.json({ 
      success: true, 
      data: users 
    });

  } catch (error) {
    console.error('Get all users error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengambil data users' 
    });
  }
};

// Get user by ID (Admin only)
const getUserById = async (req, res) => {
  try {
    const { id } = req.params;

    const [users] = await db.query(
      'SELECT id, name, email, role FROM users WHERE id = ?',
      [id]
    );

    if (users.length === 0) {
      return res.status(404).json({ 
        success: false, 
        message: 'User tidak ditemukan' 
      });
    }

    res.json({ 
      success: true, 
      data: users[0] 
    });

  } catch (error) {
    console.error('Get user error:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Terjadi kesalahan saat mengambil data user' 
    });
  }
};

module.exports = {
  getProfile,
  updateProfile,
  getAllUsers,
  getUserById
};
