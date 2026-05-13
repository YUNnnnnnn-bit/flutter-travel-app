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

// POST /api/notifications - Gửi notification
router.post('/notifications', authenticateToken, async (req, res) => {
  try {
    const {
      user_id,
      type,
      title,
      message,
      related_trip_id,
      related_offer_id,
      broadcast,
    } = req.body;

    if (!type || !title || !message) {
      return res.status(400).json({ success: false, message: 'Thiếu thông tin bắt buộc.' });
    }

    if (broadcast === true || broadcast === 'true' || broadcast === 1) {
      const [users] = await pool.execute('SELECT id FROM users');
      if (users.length === 0) {
        return res.status(404).json({ success: false, message: 'Không có user nào để gửi notification.' });
      }

      let insertedCount = 0;
      for (const user of users) {
        const [result] = await pool.execute(
          'INSERT INTO notifications (user_id, type, title, message, related_trip_id, related_offer_id) VALUES (?, ?, ?, ?, ?, ?)',
          [user.id, type, title, message, related_trip_id || null, related_offer_id || null]
        );
        if (result.insertId) insertedCount += 1;
      }

      return res.status(201).json({
        success: true,
        message: `Notification broadcast to ${insertedCount} users.`,
        data: { broadcast: true, type, title, message, count: insertedCount },
      });
    }

    if (!user_id) {
      return res.status(400).json({ success: false, message: 'User ID required if broadcast is not enabled.' });
    }

    const [users] = await pool.execute('SELECT id FROM users WHERE id = ?', [user_id]);
    if (users.length === 0) {
      return res.status(404).json({ success: false, message: 'User không tìm thấy.' });
    }

    const [result] = await pool.execute(
      'INSERT INTO notifications (user_id, type, title, message, related_trip_id, related_offer_id) VALUES (?, ?, ?, ?, ?, ?)',
      [user_id, type, title, message, related_trip_id || null, related_offer_id || null]
    );

    return res.status(201).json({
      success: true,
      message: 'Notification gửi thành công.',
      data: {
        id: result.insertId,
        user_id,
        type,
        title,
        message,
        related_trip_id: related_trip_id || null,
        related_offer_id: related_offer_id || null,
        is_read: false,
        created_at: new Date(),
      },
    });
  } catch (error) {
    console.error('Create notification error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi gửi notification.' });
  }
});

// GET /api/notifications/me - Lấy danh sách notifications của user hiện tại từ token
router.get('/notifications/me', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.id;
    const { limit = 20, offset = 0, unread_only = false } = req.query;

    const limitValue = Math.max(1, Math.min(100, parseInt(limit, 10) || 20));
    const offsetValue = Math.max(0, parseInt(offset, 10) || 0);

    let query = 'SELECT * FROM notifications WHERE user_id = ?';
    const params = [userId];

    if (unread_only === 'true') {
      query += ' AND is_read = FALSE';
    }

    query += ` ORDER BY created_at DESC LIMIT ${limitValue} OFFSET ${offsetValue}`;

    const [rows] = await pool.execute(query, params);

    // Lấy tổng số unread
    const [countRows] = await pool.execute(
      'SELECT COUNT(*) as count FROM notifications WHERE user_id = ? AND is_read = FALSE',
      [userId]
    );

    return res.json({
      success: true,
      unread_count: countRows[0].count,
      data: rows,
    });
  } catch (error) {
    console.error('Get notifications error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi lấy notifications.' });
  }
});

// GET /api/notifications/:userId - Lấy danh sách notifications của user
router.get('/notifications/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const { limit = 20, offset = 0, unread_only = false } = req.query;

    const limitValue = Math.max(1, Math.min(100, parseInt(limit, 10) || 20));
    const offsetValue = Math.max(0, parseInt(offset, 10) || 0);

    let query = 'SELECT * FROM notifications WHERE user_id = ?';
    const params = [userId];

    if (unread_only === 'true') {
      query += ' AND is_read = FALSE';
    }

    query += ` ORDER BY created_at DESC LIMIT ${limitValue} OFFSET ${offsetValue}`;

    const [rows] = await pool.execute(query, params);

    // Lấy tổng số unread
    const [countRows] = await pool.execute(
      'SELECT COUNT(*) as count FROM notifications WHERE user_id = ? AND is_read = FALSE',
      [userId]
    );

    return res.json({
      success: true,
      unread_count: countRows[0].count,
      data: rows,
    });
  } catch (error) {
    console.error('Get notifications error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi lấy notifications.' });
  }
});

// PUT /api/notifications/:notifId/read - Đánh dấu notification đã đọc
router.put('/notifications/:notifId/read', authenticateToken, async (req, res) => {
  try {
    const { notifId } = req.params;
    const userId = req.user.id;

    // Kiểm tra notification tồn tại và thuộc user
    const [notifications] = await pool.execute(
      'SELECT user_id FROM notifications WHERE id = ?',
      [notifId]
    );

    if (notifications.length === 0) {
      return res.status(404).json({ success: false, message: 'Notification không tìm thấy.' });
    }

    if (notifications[0].user_id !== userId) {
      return res.status(403).json({ success: false, message: 'Bạn chỉ có thể đánh dấu notification của mình.' });
    }

    await pool.execute(
      'UPDATE notifications SET is_read = TRUE WHERE id = ?',
      [notifId]
    );

    return res.json({
      success: true,
      message: 'Notification đánh dấu đã đọc.',
    });
  } catch (error) {
    console.error('Mark notification read error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi đánh dấu notification.' });
  }
});

// PUT /api/notifications/mark-all-read/:userId - Đánh dấu tất cả notification đã đọc
router.put('/notifications/mark-all-read/:userId', authenticateToken, async (req, res) => {
  try {
    const { userId } = req.params;
    const authUserId = req.user.id;

    // Kiểm tra user chỉ có thể mark notification của mình
    if (parseInt(userId) !== authUserId) {
      return res.status(403).json({ success: false, message: 'Bạn chỉ có thể đánh dấu notification của mình.' });
    }

    const [result] = await pool.execute(
      'UPDATE notifications SET is_read = TRUE WHERE user_id = ? AND is_read = FALSE',
      [userId]
    );

    return res.json({
      success: true,
      message: `Đánh dấu ${result.changedRows} notifications đã đọc.`,
    });
  } catch (error) {
    console.error('Mark all notifications read error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi đánh dấu tất cả notifications.' });
  }
});

// DELETE /api/notifications/:notifId - Xóa notification
router.delete('/notifications/:notifId', authenticateToken, async (req, res) => {
  try {
    const { notifId } = req.params;
    const userId = req.user.id;

    // Kiểm tra notification tồn tại và thuộc user
    const [notifications] = await pool.execute(
      'SELECT user_id FROM notifications WHERE id = ?',
      [notifId]
    );

    if (notifications.length === 0) {
      return res.status(404).json({ success: false, message: 'Notification không tìm thấy.' });
    }

    if (notifications[0].user_id !== userId) {
      return res.status(403).json({ success: false, message: 'Bạn chỉ có thể xóa notification của mình.' });
    }

    await pool.execute('DELETE FROM notifications WHERE id = ?', [notifId]);

    return res.json({
      success: true,
      message: 'Notification xóa thành công.',
    });
  } catch (error) {
    console.error('Delete notification error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi xóa notification.' });
  }
});

module.exports = router;
