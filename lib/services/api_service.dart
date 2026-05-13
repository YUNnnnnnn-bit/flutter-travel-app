import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;

class ApiService {
  // Nếu chạy Android Emulator dùng 10.0.2.2, nếu chạy iOS Simulator hoặc desktop thì có thể đổi về localhost.
  static const String baseUrl = 'http://localhost:3036/api';

  static Future<Map<String, dynamic>> _processRequest(
      Future<http.Response> Function() requestFunc) async {
    try {
      final response = await requestFunc().timeout(const Duration(seconds: 10));
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        return {'success': false, 'message': 'Dữ liệu trả về không hợp lệ.'};
      } catch (e) {
        return {
          'success': false,
          'message': 'Lỗi máy chủ (${response.statusCode}): Không thể phân tích phản hồi.'
        };
      }
    } on SocketException {
      return {'success': false, 'message': 'Không có kết nối mạng. Vui lòng kiểm tra lại internet.'};
    } on TimeoutException {
      return {'success': false, 'message': 'Kết nối quá hạn (Timeout). Vui lòng thử lại.'};
    } catch (e) {
      return {'success': false, 'message': 'Đã xảy ra lỗi kết nối: $e'};
    }
  }

  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
  }) async {
    final Uri url = Uri.parse('$baseUrl/register');
    return _processRequest(() => http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'firstName': firstName,
            'lastName': lastName,
            'email': email,
            'password': password,
            'role': role,
          }),
        ));
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final Uri url = Uri.parse('$baseUrl/login');
    return _processRequest(() => http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        ));
  }

  static Future<Map<String, dynamic>> sendOffer({
    required String senderEmail,
    required double fee,
    required String offer,
    String? tripTitle,
    String? tripLocation,
  }) async {
    final Uri url = Uri.parse('$baseUrl/send-offer');
    return _processRequest(() => http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'senderEmail': senderEmail,
            'fee': fee,
            'offer': offer,
            'tripTitle': tripTitle,
            'tripLocation': tripLocation,
          }),
        ));
  }

  static Future<Map<String, dynamic>> getOffers({String? senderEmail}) async {
    final Uri url = Uri.parse(
      '$baseUrl/offers'
      '${senderEmail != null ? '?senderEmail=${Uri.encodeComponent(senderEmail)}' : ''}',
    );
    return _processRequest(() => http.get(url));
  }

  static Future<Map<String, dynamic>> searchTrips({
    String? query,
    String? location,
  }) async {
    String url = '$baseUrl/search-trips?';
    if (location != null && location.isNotEmpty) {
      url += 'location=${Uri.encodeComponent(location)}&';
    }
    if (query != null && query.isNotEmpty) {
      url += 'q=${Uri.encodeComponent(query)}&';
    }
    return _processRequest(() => http.get(Uri.parse(url)));
  }

  static Future<Map<String, dynamic>> searchGuides({
    String? query,
    String? location,
  }) async {
    String url = '$baseUrl/search-guides?';
    if (location != null && location.isNotEmpty) {
      url += 'location=${Uri.encodeComponent(location)}&';
    }
    if (query != null && query.isNotEmpty) {
      url += 'q=${Uri.encodeComponent(query)}&';
    }
    return _processRequest(() => http.get(Uri.parse(url)));
  }

  static Future<Map<String, dynamic>> getProfile(int userId) async {
    final Uri url = Uri.parse('$baseUrl/profile/$userId');
    return _processRequest(() => http.get(url));
  }

  static Future<Map<String, dynamic>> updateProfile({
    required int userId,
    required String token,
    String? firstName,
    String? lastName,
    String? bio,
    String? phone,
    String? avatarUrl,
  }) async {
    final Uri url = Uri.parse('$baseUrl/profile/$userId');
    return _processRequest(() => http.put(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            if (firstName != null) 'firstName': firstName,
            if (lastName != null) 'lastName': lastName,
            if (bio != null) 'bio': bio,
            if (phone != null) 'phone': phone,
            if (avatarUrl != null) 'avatarUrl': avatarUrl,
          }),
        ));
  }

  static Future<Map<String, dynamic>> sendMessage({
    required int senderId,
    required int receiverId,
    String? message,
    String? imageUrl,
  }) async {
    final Uri url = Uri.parse('$baseUrl/messages');
    return _processRequest(() => http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'senderId': senderId,
            'receiverId': receiverId,
            if (message != null && message.isNotEmpty) 'message': message,
            if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
          }),
        ));
  }

  static Future<Map<String, dynamic>> getMessages(int conversationId) async {
    final Uri url = Uri.parse('$baseUrl/messages/$conversationId');
    return _processRequest(() => http.get(url));
  }

  static Future<Map<String, dynamic>> getConversations(int userId) async {
    final Uri url = Uri.parse('$baseUrl/conversations/$userId');
    return _processRequest(() => http.get(url));
  }

  static Future<int> getUnreadNotificationCount(String token) async {
    try {
      final Uri url = Uri.parse('$baseUrl/notifications/me?limit=1');
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['unread_count'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
}
