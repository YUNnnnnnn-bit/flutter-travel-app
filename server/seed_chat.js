const mysql = require('mysql2/promise');

async function seedChat() {
  const conn = await mysql.createConnection({
    host: '127.0.0.1',
    user: 'root',
    password: '',
    database: 'it23m',
  });

  try {
    const [rows] = await conn.execute(
      'SELECT id, email FROM users WHERE email IN (?, ?)',
      ['user@test.com', 'guide@test.com'],
    );

    if (rows.length < 2) {
      console.log('Không tìm thấy đủ user mẫu để tạo conversation.');
      return;
    }

    const users = {};
    rows.forEach((row) => {
      users[row.email] = row.id;
    });

    const travelerId = users['user@test.com'];
    const guideId = users['guide@test.com'];
    const orderedSender = Math.min(travelerId, guideId);
    const orderedReceiver = Math.max(travelerId, guideId);

    const [convRows] = await conn.execute(
      'SELECT id FROM conversations WHERE user1_id = ? AND user2_id = ?',
      [orderedSender, orderedReceiver],
    );

    let conversationId;
    if (convRows.length > 0) {
      conversationId = convRows[0].id;
      await conn.execute(
        'UPDATE conversations SET last_message = ?, updated_at = NOW() WHERE id = ?',
        ['Xin chào, đây là tin nhắn mẫu.', conversationId],
      );
      console.log('Conversation sample updated:', conversationId);
    } else {
      const [result] = await conn.execute(
        'INSERT INTO conversations (user1_id, user2_id, last_message) VALUES (?, ?, ?)',
        [orderedSender, orderedReceiver, 'Xin chào, đây là tin nhắn mẫu.'],
      );
      conversationId = result.insertId;
      console.log('Conversation sample created:', conversationId);
    }

    const [messageExist] = await conn.execute(
      'SELECT id FROM messages WHERE conversation_id = ? AND message = ? LIMIT 1',
      [conversationId, 'Xin chào, đây là tin nhắn mẫu.'],
    );

    if (messageExist.length === 0) {
      await conn.execute(
        'INSERT INTO messages (conversation_id, sender_id, receiver_id, message) VALUES (?, ?, ?, ?)',
        [conversationId, travelerId, guideId, 'Xin chào, đây là tin nhắn mẫu.'],
      );
      await conn.execute(
        'INSERT INTO messages (conversation_id, sender_id, receiver_id, message) VALUES (?, ?, ?, ?)',
        [conversationId, guideId, travelerId, 'Chào bạn! Đây là phản hồi mẫu.'],
      );
      console.log('Sample messages inserted.');
    } else {
      console.log('Sample message already exists.');
    }
  } catch (err) {
    console.error('Lỗi khi thêm dữ liệu sample:', err.message);
  } finally {
    await conn.end();
  }
}

seedChat();
