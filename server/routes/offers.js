const express = require('express');
const pool = require('../db');

const router = express.Router();

router.post('/send-offer', async (req, res) => {
  try {
    const { senderEmail, fee, offer, tripTitle, tripLocation } = req.body;

    if (!senderEmail || !fee || !offer) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng cung cấp email, phí và nội dung offer.',
      });
    }

    const [result] = await pool.execute(
      'INSERT INTO offers (sender_email, fee, offer_text, trip_title, trip_location) VALUES (?, ?, ?, ?, ?)',
      [senderEmail, fee, offer, tripTitle || null, tripLocation || null],
    );

    return res.status(201).json({
      success: true,
      message: 'Gửi offer thành công.',
      data: {
        id: result.insertId,
        senderEmail,
        fee,
        offer,
        tripTitle: tripTitle || null,
        tripLocation: tripLocation || null,
      },
    });
  } catch (error) {
    console.error('Send offer error:', error);
    return res.status(500).json({
      success: false,
      message: 'Lỗi server khi gửi offer: ' + error.message,
    });
  }
});

router.get('/offers', async (req, res) => {
  try {
    const senderEmail = req.query.senderEmail;
    let query = `SELECT o.id, o.sender_email, u.first_name, u.last_name, u.role, o.fee, o.offer_text, o.trip_title, o.trip_location, o.status, o.created_at
                 FROM offers o
                 LEFT JOIN users u ON o.sender_email = u.email`;
    const params = [];

    if (senderEmail) {
      query += ' WHERE o.sender_email = ?';
      params.push(senderEmail);
    }

    query += ' ORDER BY o.created_at DESC';

    const [rows] = await pool.execute(query, params);

    return res.json({
      success: true,
      data: rows,
    });
  } catch (error) {
    console.error('Get offers error:', error);
    return res.status(500).json({
      success: false,
      message: 'Lỗi server khi lấy danh sách offer.',
    });
  }
});

module.exports = router;
