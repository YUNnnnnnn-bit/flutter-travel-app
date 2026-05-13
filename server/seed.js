const bcrypt = require('bcrypt');
const pool = require('./db');

async function seedUser() {
  try {
    const email = 'user@test.com';
    const password = '1234567890';
    const firstName = 'Test';
    const lastName = 'User';
    const role = 'traveler';

    const passwordHash = await bcrypt.hash(password, 10);

    const [existing] = await pool.execute('SELECT id FROM users WHERE email = ?', [email]);
    let userId;

    if (existing.length > 0) {
      userId = existing[0].id;
      await pool.execute(
        'UPDATE users SET first_name = ?, last_name = ?, password_hash = ?, role = ? WHERE email = ?',
        [firstName, lastName, passwordHash, role, email]
      );
      console.log('✓ User updated successfully');
    } else {
      const [result] = await pool.execute(
        'INSERT INTO users (first_name, last_name, email, password_hash, role) VALUES (?, ?, ?, ?, ?)',
        [firstName, lastName, email, passwordHash, role]
      );
      userId = result.insertId;
      console.log('✓ User created successfully');
    }

    console.log('Email:', email);
    console.log('Password:', password);
    console.log('Role:', role);

    await seedNotifications(userId);
    process.exit(0);
  } catch (error) {
    console.error('Error:', error.message);
    process.exit(1);
  }
}

async function seedNotifications(userId) {
  try {
    const [users] = await pool.execute('SELECT id, email FROM users');
    const userIds = users.map((user) => user.id);

    const sampleNotifications = [
      {
        user_id: userId,
        type: 'offer',
        title: 'New offer received',
        message: 'You have received a new offer for Danang - Ba Na - Hoi An Tour from Guide Test.',
        related_trip_id: 1,
        related_offer_id: 1,
      },
      {
        user_id: userId,
        type: 'trip',
        title: 'Trip confirmed',
        message: 'Your trip "Danang Beach & Culture" has been confirmed by Guide Test.',
        related_trip_id: 3,
        related_offer_id: null,
      },
      {
        user_id: userId,
        type: 'payment',
        title: 'Payment received',
        message: 'Your payment for the Mekong Delta Adventure has been processed successfully.',
        related_trip_id: 6,
        related_offer_id: null,
      },
      {
        user_id: userId,
        type: 'review',
        title: 'Leave a review',
        message: 'Please leave a review for your recent trip to Ho Chi Minh City Discovery.',
        related_trip_id: 2,
        related_offer_id: null,
      },
      {
        user_id: null,
        type: 'system',
        title: 'System update',
        message: 'This is a notification sent to every user.',
        related_trip_id: null,
        related_offer_id: null,
        broadcast: true,
      },
    ];

    for (const notification of sampleNotifications) {
      if (notification.broadcast) {
        for (const targetUserId of userIds) {
          const [existing] = await pool.execute(
            'SELECT id FROM notifications WHERE user_id = ? AND title = ? AND type = ?',
            [targetUserId, notification.title, notification.type]
          );

          if (existing.length === 0) {
            await pool.execute(
              'INSERT INTO notifications (user_id, type, title, message, related_trip_id, related_offer_id) VALUES (?, ?, ?, ?, ?, ?)',
              [
                targetUserId,
                notification.type,
                notification.title,
                notification.message,
                notification.related_trip_id,
                notification.related_offer_id,
              ]
            );
          }
        }
      } else {
        const [existing] = await pool.execute(
          'SELECT id FROM notifications WHERE user_id = ? AND title = ? AND type = ?',
          [notification.user_id, notification.title, notification.type]
        );

        if (existing.length === 0) {
          await pool.execute(
            'INSERT INTO notifications (user_id, type, title, message, related_trip_id, related_offer_id) VALUES (?, ?, ?, ?, ?, ?)',
            [
              notification.user_id,
              notification.type,
              notification.title,
              notification.message,
              notification.related_trip_id,
              notification.related_offer_id,
            ]
          );
        }
      }
    }

    console.log('✓ Sample notifications seeded.');
  } catch (error) {
    console.error('Error seeding notifications:', error.message);
  }
}

seedUser();
