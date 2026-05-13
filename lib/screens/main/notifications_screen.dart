import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';
import '../../services/session.dart';
import '../../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Notification>> _futureNotifications;
  int unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _futureNotifications = _fetchNotifications();
  }

  Future<List<Notification>> _fetchNotifications() async {
    final token = Session.currentToken;
    if (token == null || token.isEmpty) {
      throw Exception('User not authenticated. Please sign in again.');
    }

    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/notifications/me?limit=50'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        unreadCount = jsonData['unread_count'] ?? 0;
        final data = jsonData['data'] as List;
        return data.map((json) => Notification.fromJson(json)).toList();
      } else {
        final body = response.body;
        print('Failed to load notifications: ${response.statusCode} $body');
        throw Exception(
          'Failed to load notifications: ${response.statusCode}. $body',
        );
      }
    } catch (e) {
      print('Error fetching notifications: $e');
      rethrow;
    }
  }

  void _refreshNotifications() {
    setState(() {
      _futureNotifications = _fetchNotifications();
    });
  }

  void _markAsRead(int notificationId) async {
    final token = Session.currentToken ?? '';

    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/notifications/$notificationId/read'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        _refreshNotifications();
      }
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  void _deleteNotification(int notificationId) async {
    final token = Session.currentToken ?? '';

    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}/notifications/$notificationId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Notification deleted')));
        _refreshNotifications();
      }
    } catch (e) {
      print('Error deleting notification: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<List<Notification>>(
        future: _futureNotifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                children: [
                  Container(
                    height: 180,
                    width: double.infinity,
                    color: AppTheme.primaryColor,
                    child: const Stack(
                      children: [
                        Center(
                          child: Text(
                            'Notifications',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Lỗi tải notifications:\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),
              ),
            );
          }

          final notifications = snapshot.data ?? [];

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 180.0,
                floating: false,
                pinned: true,
                elevation: 0,
                backgroundColor: AppTheme.primaryColor,
                leading: null,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 24, bottom: 64),
                  title: const Text(
                    'Notifications',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(color: AppTheme.primaryColor),
                      Container(color: Colors.black.withOpacity(0.1)),
                    ],
                  ),
                ),
              ),
              if (notifications.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.notifications_off,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text('No notifications yet'),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final notification = notifications[index];
                    return _NotificationItem(
                      notification: notification,
                      onMarkAsRead: () => _markAsRead(notification.id),
                      onDelete: () => _deleteNotification(notification.id),
                    );
                  }, childCount: notifications.length),
                ),
            ],
          );
        },
      ),
    );
  }
}

class Notification {
  final int id;
  final int user_id;
  final String type;
  final String title;
  final String message;
  final int? related_trip_id;
  final int? related_offer_id;
  final bool is_read;
  final DateTime? created_at;

  Notification({
    required this.id,
    required this.user_id,
    required this.type,
    required this.title,
    required this.message,
    this.related_trip_id,
    this.related_offer_id,
    required this.is_read,
    this.created_at,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      user_id: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id'].toString()) ?? 0,
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      related_trip_id: json['related_trip_id'] != null
          ? (json['related_trip_id'] is int
                ? json['related_trip_id']
                : int.tryParse(json['related_trip_id'].toString()))
          : null,
      related_offer_id: json['related_offer_id'] != null
          ? (json['related_offer_id'] is int
                ? json['related_offer_id']
                : int.tryParse(json['related_offer_id'].toString()))
          : null,
      is_read:
          json['is_read'] == 1 ||
          json['is_read'] == true ||
          json['is_read'] == '1' ||
          json['is_read'] == 'true',
      created_at: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final Notification notification;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;

  const _NotificationItem({
    required this.notification,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  Color _getTypeColor() {
    switch (notification.type) {
      case 'offer':
        return const Color(0xFFFFC107);
      case 'payment':
        return const Color(0xFF4CAF50);
      case 'review':
        return const Color(0xFF2196F3);
      case 'trip':
        return const Color(0xFF9C27B0);
      case 'message':
        return const Color(0xFFFF5722);
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getTypeIcon() {
    switch (notification.type) {
      case 'offer':
        return Icons.card_giftcard;
      case 'payment':
        return Icons.attach_money;
      case 'review':
        return Icons.rate_review;
      case 'trip':
        return Icons.location_on;
      case 'message':
        return Icons.mail;
      default:
        return Icons.notifications;
    }
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.month}/${dateTime.day}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: notification.is_read
            ? Colors.white
            : Colors.blue.withOpacity(0.05),
        border: Border(bottom: BorderSide(color: Colors.grey[200]!, width: 1)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type badge
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getTypeColor().withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(_getTypeIcon(), color: _getTypeColor(), size: 24),
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatTime(notification.created_at),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Actions
            PopupMenuButton(
              itemBuilder: (context) => [
                if (!notification.is_read)
                  PopupMenuItem(
                    onTap: onMarkAsRead,
                    child: const Row(
                      children: [
                        Icon(Icons.done, size: 18),
                        SizedBox(width: 8),
                        Text('Mark as read'),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  onTap: onDelete,
                  child: const Row(
                    children: [
                      Icon(Icons.delete, size: 18, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
