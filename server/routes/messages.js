const express = require('express');
const pool = require('../db');

const router = express.Router();

router.post('/messages', async (req, res) => {
  try {
    const { senderId, receiverId, message, imageUrl } = req.body;

    if (!senderId || !receiverId || (!message || message.trim() === '') && !imageUrl) {
      return res.status(400).json({ success: false, message: 'senderId, receiverId và message hoặc imageUrl là bắt buộc.' });
    }

    if (senderId === receiverId) {
      return res.status(400).json({ success: false, message: 'senderId và receiverId phải khác nhau.' });
    }

    const [users] = await pool.execute(
      'SELECT id FROM users WHERE id IN (?, ?)',
      [senderId, receiverId],
    );

    if (users.length < 2) {
      return res.status(404).json({ success: false, message: 'Không tìm thấy sender hoặc receiver.' });
    }

    const [orderedSender, orderedReceiver] = senderId < receiverId
      ? [senderId, receiverId]
      : [receiverId, senderId];

    const [existingConversationRows] = await pool.execute(
      'SELECT id FROM conversations WHERE user1_id = ? AND user2_id = ?',
      [orderedSender, orderedReceiver],
    );

    let conversationId;
    const displayText = message || '[Image]';
    if (existingConversationRows.length > 0) {
      conversationId = existingConversationRows[0].id;
      await pool.execute(
        'UPDATE conversations SET last_message = ?, updated_at = NOW() WHERE id = ?',
        [displayText, conversationId],
      );
    } else {
      const [insertResult] = await pool.execute(
        'INSERT INTO conversations (user1_id, user2_id, last_message) VALUES (?, ?, ?)',
        [orderedSender, orderedReceiver, displayText],
      );
      conversationId = insertResult.insertId;
    }

    const [messageResult] = await pool.execute(
      'INSERT INTO messages (conversation_id, sender_id, receiver_id, message, image_url) VALUES (?, ?, ?, ?, ?)',
      [conversationId, senderId, receiverId, message || '', imageUrl || null],
    );

    return res.status(201).json({
      success: true,
      message: 'Tin nhắn đã được gửi.',
      data: {
        conversationId,
        messageId: messageResult.insertId,
      },
    });
  } catch (error) {
    console.error('Messages POST error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi gửi tin nhắn.' });
  }
});

router.get('/messages/:conversationId', async (req, res) => {
  try {
    const { conversationId } = req.params;

    const [conversationRows] = await pool.execute(
      'SELECT id FROM conversations WHERE id = ?',
      [conversationId],
    );

    if (conversationRows.length === 0) {
      return res.status(404).json({ success: false, message: 'Conversation không tồn tại.' });
    }

    const [messages] = await pool.execute(
      `SELECT id, conversation_id AS conversationId, sender_id AS senderId, receiver_id AS receiverId,
              message, image_url AS imageUrl, created_at AS createdAt
       FROM messages
       WHERE conversation_id = ?
       ORDER BY created_at ASC`,
      [conversationId],
    );

    return res.json({ success: true, data: messages });
  } catch (error) {
    console.error('Messages GET error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi lấy lịch sử chat.' });
  }
});

router.get('/conversations/:userId', async (req, res) => {
  try {
    const { userId } = req.params;

    const [userRows] = await pool.execute(
      'SELECT id FROM users WHERE id = ?',
      [userId],
    );

    if (userRows.length === 0) {
      return res.status(404).json({ success: false, message: 'User không tồn tại.' });
    }

    const [conversations] = await pool.execute(
      `SELECT
         c.id AS conversationId,
         c.last_message AS lastMessage,
         c.updated_at AS updatedAt,
         IF(c.user1_id = ?, c.user2_id, c.user1_id) AS partnerId,
         u.first_name AS partnerFirstName,
         u.last_name AS partnerLastName,
         u.email AS partnerEmail,
         u.role AS partnerRole,
         u.avatar_url AS partnerAvatarUrl
       FROM conversations c
       JOIN users u ON u.id = IF(c.user1_id = ?, c.user2_id, c.user1_id)
       WHERE c.user1_id = ? OR c.user2_id = ?
       ORDER BY c.updated_at DESC`,
      [userId, userId, userId, userId],
    );

    return res.json({ success: true, data: conversations });
  } catch (error) {
    console.error('Conversations GET error:', error);
    return res.status(500).json({ success: false, message: 'Lỗi server khi lấy danh sách conversations.' });
  }
});

module.exports = router;
