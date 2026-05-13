const express = require('express');
const jwt = require('jsonwebtoken');
const pool = require('../db');

const router = express.Router();

// Middleware để verify JWT token
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({ success: false, message: 'Access token required.' });
  }

  jwt.verify(token, process.env.JWT_SECRET || 'replace_with_secret', (err, user) => {
    if (err) {
      return res.status(403).json({ success: false, message: 'Invalid token.' });
    }
    req.user = user; // user chứa { id, email }
    next();
  });
};

// POST /api/trips - Tạo trip mới (chỉ guide được phép)
router.post('/trips', authenticateToken, async (req, res) => {
  try {
    const { title, description, duration, price, location, image_url } = req.body;
    const userId = req.user.id;

    // Kiểm tra user là guide
    const [users] = await pool.execute(
      'SELECT role FROM users WHERE id = ?',
      [userId]
    );

    if (users.length === 0 || users[0].role !== 'guide') {
      return res.status(403).json({ success: false, message: 'Chỉ guide mới được tạo trip.' });
    }

    // Validate input
    if (!title || !duration || !price || !location) {
      return res.status(400).json({ success: false, message: 'Thiếu thông tin bắt buộc.' });
    }

    const [result] = await pool.execute(
      'INSERT INTO trips (guide_id, title, description, duration, price, location, image_url) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [userId, title, description || null, duration, price, location, image_url || null]
    );

    return res.status(201).json({
      success: true,
      message: 'Trip tạo thành công.',
      data: {
        id: result.insertId,
        guide_id: userId,
        title,
        description,
        duration,
        price,
        location,
        image_url,
      },
    });
  } catch (error) {
    console.error('Create trip error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi tạo trip.' });
  }
});

// GET /api/trips - Lấy danh sách trips (có thể filter)
router.get('/trips', async (req, res) => {
  try {
    const { location, minPrice, maxPrice, limit = 20, offset = 0 } = req.query;

    let query = `
      SELECT 
        t.id, 
        t.guide_id, 
        t.title, 
        t.description,
        t.duration, 
        t.price, 
        t.location, 
        t.image_url,
        t.status,
        t.created_at,
        u.first_name,
        u.last_name
      FROM trips t
      JOIN users u ON t.guide_id = u.id
      WHERE t.status = 'active'
    `;
    const params = [];

    if (location) {
      query += ' AND t.location LIKE ?';
      params.push(`%${location}%`);
    }

    if (minPrice !== undefined) {
      query += ' AND t.price >= ?';
      params.push(parseFloat(minPrice));
    }

    if (maxPrice !== undefined) {
      query += ' AND t.price <= ?';
      params.push(parseFloat(maxPrice));
    }

    query += ' ORDER BY t.created_at DESC LIMIT ? OFFSET ?';
    params.push(parseInt(limit), parseInt(offset));

    const [rows] = await pool.execute(query, params);

    return res.json({
      success: true,
      data: rows.map(trip => ({
        id: trip.id,
        guide_id: trip.guide_id,
        guide_name: `${trip.first_name} ${trip.last_name}`,
        title: trip.title,
        description: trip.description,
        duration: trip.duration,
        price: trip.price,
        location: trip.location,
        image_url: trip.image_url,
        status: trip.status,
        created_at: trip.created_at,
      })),
    });
  } catch (error) {
    console.error('Get trips error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi lấy danh sách trips.' });
  }
});

// GET /api/trips/:tripId - Lấy chi tiết trip
router.get('/trips/:tripId', async (req, res) => {
  try {
    const { tripId } = req.params;

    const [rows] = await pool.execute(
      `SELECT 
        t.id, 
        t.guide_id, 
        t.title, 
        t.description,
        t.duration, 
        t.price, 
        t.location, 
        t.image_url,
        t.status,
        t.created_at,
        t.updated_at,
        u.id as user_id,
        u.first_name,
        u.last_name,
        u.email,
        u.avatar_url,
        u.phone,
        u.bio
      FROM trips t
      JOIN users u ON t.guide_id = u.id
      WHERE t.id = ?`,
      [tripId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Trip không tìm thấy.' });
    }

    const trip = rows[0];
    return res.json({
      success: true,
      data: {
        id: trip.id,
        title: trip.title,
        description: trip.description,
        duration: trip.duration,
        price: trip.price,
        location: trip.location,
        image_url: trip.image_url,
        status: trip.status,
        created_at: trip.created_at,
        updated_at: trip.updated_at,
        guide: {
          id: trip.user_id,
          first_name: trip.first_name,
          last_name: trip.last_name,
          email: trip.email,
          avatar_url: trip.avatar_url,
          phone: trip.phone,
          bio: trip.bio,
        },
      },
    });
  } catch (error) {
    console.error('Get trip detail error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi lấy chi tiết trip.' });
  }
});

// PUT /api/trips/:tripId - Cập nhật trip (chỉ owner guide)
router.put('/trips/:tripId', authenticateToken, async (req, res) => {
  try {
    const { tripId } = req.params;
    const userId = req.user.id;
    const { title, description, duration, price, location, image_url, status } = req.body;

    // Kiểm tra trip tồn tại và user là owner
    const [trips] = await pool.execute(
      'SELECT guide_id FROM trips WHERE id = ?',
      [tripId]
    );

    if (trips.length === 0) {
      return res.status(404).json({ success: false, message: 'Trip không tìm thấy.' });
    }

    if (trips[0].guide_id !== userId) {
      return res.status(403).json({ success: false, message: 'Bạn chỉ có thể sửa trip của mình.' });
    }

    // Cập nhật
    const updates = [];
    const params = [];

    if (title !== undefined) {
      updates.push('title = ?');
      params.push(title);
    }
    if (description !== undefined) {
      updates.push('description = ?');
      params.push(description);
    }
    if (duration !== undefined) {
      updates.push('duration = ?');
      params.push(duration);
    }
    if (price !== undefined) {
      updates.push('price = ?');
      params.push(price);
    }
    if (location !== undefined) {
      updates.push('location = ?');
      params.push(location);
    }
    if (image_url !== undefined) {
      updates.push('image_url = ?');
      params.push(image_url);
    }
    if (status !== undefined) {
      updates.push('status = ?');
      params.push(status);
    }

    if (updates.length === 0) {
      return res.status(400).json({ success: false, message: 'Không có gì để cập nhật.' });
    }

    updates.push('updated_at = CURRENT_TIMESTAMP');
    params.push(tripId);

    const query = `UPDATE trips SET ${updates.join(', ')} WHERE id = ?`;
    await pool.execute(query, params);

    return res.json({
      success: true,
      message: 'Trip cập nhật thành công.',
    });
  } catch (error) {
    console.error('Update trip error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi cập nhật trip.' });
  }
});

// DELETE /api/trips/:tripId - Xóa trip (chỉ owner guide)
router.delete('/trips/:tripId', authenticateToken, async (req, res) => {
  try {
    const { tripId } = req.params;
    const userId = req.user.id;

    // Kiểm tra trip tồn tại và user là owner
    const [trips] = await pool.execute(
      'SELECT guide_id FROM trips WHERE id = ?',
      [tripId]
    );

    if (trips.length === 0) {
      return res.status(404).json({ success: false, message: 'Trip không tìm thấy.' });
    }

    if (trips[0].guide_id !== userId) {
      return res.status(403).json({ success: false, message: 'Bạn chỉ có thể xóa trip của mình.' });
    }

    await pool.execute('DELETE FROM trips WHERE id = ?', [tripId]);

    return res.json({
      success: true,
      message: 'Trip xóa thành công.',
    });
  } catch (error) {
    console.error('Delete trip error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi xóa trip.' });
  }
});

// GET /api/trips/guide/:guideId - Lấy tất cả trips của một guide
router.get('/trips/guide/:guideId', async (req, res) => {
  try {
    const { guideId } = req.params;

    const [rows] = await pool.execute(
      `SELECT 
        id, guide_id, title, description, duration, price, location, image_url, status, created_at, updated_at
      FROM trips
      WHERE guide_id = ?
      ORDER BY created_at DESC`,
      [guideId]
    );

    return res.json({
      success: true,
      data: rows,
    });
  } catch (error) {
    console.error('Get guide trips error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi lấy trips của guide.' });
  }
});

module.exports = router;
