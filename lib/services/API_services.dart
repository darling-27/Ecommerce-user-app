import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Updated base URL with the provided IP address
  static const String baseUrl = 'http://10.82.159.214:3000/api'; 

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // --- Auth ---
  static Future<http.Response> login(String email, String password) async {
    return await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: await _getHeaders(),
      body: jsonEncode({'email': email, 'password': password}),
    );
  }

  static Future<http.Response> register(Map<String, dynamic> userData) async {
    return await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: await _getHeaders(),
      body: jsonEncode(userData),
    );
  }

  static Future<http.Response> forgotPassword(String email) async {
    return await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: await _getHeaders(),
      body: jsonEncode({'email': email}),
    );
  }

  static Future<http.Response> resetPassword(String token, String newPassword) async {
    return await http.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: await _getHeaders(),
      body: jsonEncode({'token': token, 'password': newPassword}),
    );

  }

  static Future<http.Response> getProfile() async {
    return await http.get(Uri.parse('$baseUrl/auth/me'), headers: await _getHeaders());
  }

  static Future<http.Response> updateProfile(Map<String, dynamic> data) async {
    return await http.put(
      Uri.parse('$baseUrl/auth/me'),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );
  }

  static Future<http.Response> logout() async {
    return await http.post(Uri.parse('$baseUrl/auth/logout'), headers: await _getHeaders());
  }

  // --- Admin ---
  static Future<http.Response> getAdminUsers() async {
    return await http.get(Uri.parse('$baseUrl/admin/users'), headers: await _getHeaders());
  }

  // --- Products ---
  static Future<http.Response> getProducts() async {
    return await http.get(Uri.parse('$baseUrl/products'), headers: await _getHeaders());
  }

  static Future<http.Response> getProductDetails(String productId) async {
    return await http.get(Uri.parse('$baseUrl/products/$productId'), headers: await _getHeaders());
  }

  static Future<http.Response> getProductsBySeller(String sellerId) async {
    return await http.get(Uri.parse('$baseUrl/products/seller/$sellerId'), headers: await _getHeaders());
  }

  static Future<http.Response> searchProducts(String query) async {
    final encoded = Uri.encodeQueryComponent(query);
    return await http.get(Uri.parse('$baseUrl/products/search?q=$encoded'), headers: await _getHeaders());
  }

  // --- Cart ---
  static Future<http.Response> getCart() async {
    return await http.get(Uri.parse('$baseUrl/cart'), headers: await _getHeaders());
  }

  static Future<http.Response> addToCart(String productId, int quantity) async {
    return await http.post(
      Uri.parse('$baseUrl/cart/add'),
      headers: await _getHeaders(),
      body: jsonEncode({'productId': productId, 'quantity': quantity}),
    );
  }

  static Future<http.Response> updateCart(String itemId, int quantity) async {
    return await http.put(
      Uri.parse('$baseUrl/cart/update'),
      headers: await _getHeaders(),
      body: jsonEncode({'itemId': itemId, 'quantity': quantity}),
    );
  }

  static Future<http.Response> removeFromCart(String itemId) async {
    return await http.delete(Uri.parse('$baseUrl/cart/remove/$itemId'), headers: await _getHeaders());
  }

  static Future<http.Response> clearCart() async {
    return await http.delete(Uri.parse('$baseUrl/cart/clear'), headers: await _getHeaders());
  }

  // --- Orders ---
  static Future<http.Response> createOrder(Map<String, dynamic> orderData) async {
    return await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: await _getHeaders(),
      body: jsonEncode(orderData),
    );
  }

  static Future<http.Response> getUserOrders() async {
    return await http.get(Uri.parse('$baseUrl/orders/user/orders'), headers: await _getHeaders());
  }

  static Future<http.Response> getOrderDetails(String orderId) async {
    return await http.get(Uri.parse('$baseUrl/orders/user/orders/$orderId'), headers: await _getHeaders());
  }

  static Future<http.Response> cancelOrder(String orderId) async {
    return await http.post(Uri.parse('$baseUrl/orders/user/orders/$orderId/cancel'), headers: await _getHeaders());
  }

  static Future<http.Response> trackOrder(String orderId) async {
    return await http.get(Uri.parse('$baseUrl/orders/user/orders/$orderId/track'), headers: await _getHeaders());
  }

  // --- Wishlist ---
  static Future<http.Response> getWishlist() async {
    return await http.get(Uri.parse('$baseUrl/wishlist'), headers: await _getHeaders());
  }

  static Future<http.Response> addToWishlist(String productId) async {
    return await http.post(
      Uri.parse('$baseUrl/wishlist/add'),
      headers: await _getHeaders(),
      body: jsonEncode({'productId': productId}),
    );
  }

  static Future<http.Response> removeFromWishlist(String productId) async {
    return await http.delete(Uri.parse('$baseUrl/wishlist/remove/$productId'), headers: await _getHeaders());
  }

  // --- Reviews ---
  static Future<http.Response> getReviewsForProduct(String productId) async {
    return await http.get(Uri.parse('$baseUrl/reviews/product/$productId'), headers: await _getHeaders());
  }

  static Future<http.Response> createReview(Map<String, dynamic> reviewData) async {
    return await http.post(
      Uri.parse('$baseUrl/reviews'),
      headers: await _getHeaders(),
      body: jsonEncode(reviewData),
    );
  }

  static Future<http.Response> updateReview(String reviewId, Map<String, dynamic> reviewData) async {
    return await http.put(
      Uri.parse('$baseUrl/reviews/$reviewId'),
      headers: await _getHeaders(),
      body: jsonEncode(reviewData),
    );
  }

  static Future<http.Response> deleteReview(String reviewId) async {
    return await http.delete(Uri.parse('$baseUrl/reviews/$reviewId'), headers: await _getHeaders());
  }

  // --- Banners ---
  static Future<http.Response> getActiveBanners() async {
    return await http.get(Uri.parse('$baseUrl/banners/active'), headers: await _getHeaders());
  }

  static Future<http.Response> trackBannerClick(String bannerId) async {
    return await http.post(Uri.parse('$baseUrl/banners/$bannerId/click'), headers: await _getHeaders());
  }

  // --- Notifications ---
  static Future<http.Response> getNotifications() async {
    return await http.get(Uri.parse('$baseUrl/notifications'), headers: await _getHeaders());
  }

  static Future<http.Response> markNotificationRead(String id) async {
    return await http.put(Uri.parse('$baseUrl/notifications/$id/read'), headers: await _getHeaders());
  }

  static Future<http.Response> markAllNotificationsRead() async {
    return await http.put(Uri.parse('$baseUrl/notifications/read-all'), headers: await _getHeaders());
  }

  static Future<http.Response> getOrderNotifications() async {
    return await http.get(Uri.parse('$baseUrl/notifications/orders/my-orders'), headers: await _getHeaders());
  }

  // --- Payments ---
  static Future<http.Response> createPaymentOrder(double amount) async {
    return await http.post(
      Uri.parse('$baseUrl/payments/create-order'),
      headers: await _getHeaders(),
      body: jsonEncode({'amount': amount}),
    );
  }

  static Future<http.Response> verifyPayment(Map<String, dynamic> data) async {
    return await http.post(
      Uri.parse('$baseUrl/payments/verify'),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );
  }

  static Future<http.Response> getPaymentHistory() async {
    return await http.get(Uri.parse('$baseUrl/payments/history'), headers: await _getHeaders());
  }

  // --- Chat ---
  static Future<http.Response> getChats() async {
    return await http.get(Uri.parse('$baseUrl/chat'), headers: await _getHeaders());
  }

  static Future<http.Response> getChatMessages(String chatId) async {
    return await http.get(Uri.parse('$baseUrl/chat/$chatId'), headers: await _getHeaders());
  }

  static Future<http.Response> sendMessage(Map<String, dynamic> messageData) async {
    return await http.post(
      Uri.parse('$baseUrl/chat/send'),
      headers: await _getHeaders(),
      body: jsonEncode(messageData),
    );
  }

  // --- Support ---
  static Future<http.Response> getSupportTickets() async {
    return await http.get(Uri.parse('$baseUrl/support/tickets'), headers: await _getHeaders());
  }

  static Future<http.Response> createSupportTicket(Map<String, dynamic> data) async {
    return await http.post(
      Uri.parse('$baseUrl/support/tickets'),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );
  }

  static Future<http.Response> getSupportTicket(String ticketId) async {
    return await http.get(Uri.parse('$baseUrl/support/tickets/$ticketId'), headers: await _getHeaders());
  }

  static Future<http.Response> addSupportMessage(String ticketId, Map<String, dynamic> message) async {
    return await http.post(
      Uri.parse('$baseUrl/support/tickets/$ticketId/messages'),
      headers: await _getHeaders(),
      body: jsonEncode(message),
    );
  }
}
