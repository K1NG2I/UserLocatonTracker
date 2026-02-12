import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

import '../models/models.dart';

class ApiClient {
  ApiClient(this.baseUrl);

  final String baseUrl;

  static ApiClient create() {
    const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredBaseUrl.isNotEmpty) {
      return ApiClient(configuredBaseUrl);
    }

    if (kIsWeb) {
      final scheme = Uri.base.scheme == 'https' ? 'https' : 'http';
      return ApiClient('$scheme://${Uri.base.host}:5000');
    }

    final host = defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return ApiClient('http://$host:5000');
  }

  Future<List<Rank>> fetchRanks() async {
    final uri = Uri.parse('$baseUrl/ranks');
    final res = await http.get(uri);
    _ensureSuccess(res);
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => Rank.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<User>> fetchUsers() async {
    final uri = Uri.parse('$baseUrl/users');
    final res = await http.get(uri);
    _ensureSuccess(res);
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<User> login({
    required String username,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/auth/login');
    final payload = {'username': username, 'password': password};
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload));
    _ensureSuccess(res);
    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<User> register({
    required String username,
    required String password,
    required String aadhaar,
    required int rankId,
    required String createdBy,
  }) async {
    final uri = Uri.parse('$baseUrl/auth/register');
    final payload = {
      'username': username,
      'password': password,
      'aadhaar': aadhaar,
      'rankId': rankId,
      'createdBy': createdBy,
    };
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload));
    _ensureSuccess(res);
    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<User> createUser({
    required String username,
    required String password,
    required String aadhaar,
    required int rankId,
    required String createdBy,
  }) async {
    final uri = Uri.parse('$baseUrl/users');
    final payload = {
      'username': username,
      'password': password,
      'aadhaar': aadhaar,
      'rankId': rankId,
      'createdBy': createdBy,
    };
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload));
    _ensureSuccess(res);
    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<LocationEntry>> fetchLocations(int userId) async {
    final uri = Uri.parse('$baseUrl/locations/$userId');
    final res = await http.get(uri);
    _ensureSuccess(res);
    final data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => LocationEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<LocationEntry> createLocation({
    required int userId,
    required double latitude,
    required double longitude,
    String? label,
    double? accuracyMeters,
    required String createdBy,
  }) async {
    final uri = Uri.parse('$baseUrl/locations');
    final payload = {
      'userId': userId,
      'latitude': latitude,
      'longitude': longitude,
      'label': label,
      'accuracyMeters': accuracyMeters,
      'createdBy': createdBy,
    };
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload));
    _ensureSuccess(res);
    return LocationEntry.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<MapPoint>> fetchVisibleLocations(int userId) async {
    final uri = Uri.parse('$baseUrl/locations/latest-visible/$userId');
    final res = await http.get(uri);
    _ensureSuccess(res);
    final data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => MapPoint.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<UserActivityLog>> fetchUserActivityLogs({
    required int userId,
    required int requesterUserId,
    DateTime? from,
    DateTime? to,
  }) async {
    final params = <String, String>{
      'requesterUserId': requesterUserId.toString(),
    };
    if (from != null) params['from'] = from.toIso8601String();
    if (to != null) params['to'] = to.toIso8601String();

    final uri = Uri.parse('$baseUrl/user-logs/$userId').replace(
      queryParameters: params,
    );
    final res = await http.get(uri);
    _ensureSuccess(res);
    final data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => UserActivityLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LoginLog>> fetchLoginLogs(int userId) async {
    final uri = Uri.parse('$baseUrl/login-logs/$userId');
    final res = await http.get(uri);
    _ensureSuccess(res);
    final data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => LoginLog.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<LoginLog> createLoginLog({
    required int userId,
    required DateTime loggedInAt,
    DateTime? loggedOutAt,
    required bool isLoggedIn,
    required String createdBy,
  }) async {
    final uri = Uri.parse('$baseUrl/login-logs');
    final payload = {
      'userId': userId,
      'loggedInAt': loggedInAt.toIso8601String(),
      'loggedOutAt': loggedOutAt?.toIso8601String(),
      'isLoggedIn': isLoggedIn,
      'createdBy': createdBy,
    };
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload));
    _ensureSuccess(res);
    return LoginLog.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<LoginLog> logoutLoginLog({
    required int loginLogId,
    required String updatedBy,
  }) async {
    final uri = Uri.parse('$baseUrl/login-logs/$loginLogId/logout');
    final payload = {'updatedBy': updatedBy};
    final res = await http.put(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload));
    _ensureSuccess(res);
    return LoginLog.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<User> updateUser({
    required int userId,
    String? username,
    String? password,
    String? aadhaar,
    int? rankId,
    bool? isActive,
    required String updatedBy,
  }) async {
    final uri = Uri.parse('$baseUrl/users/$userId');
    final payload = {
      'username': username,
      'password': password,
      'aadhaar': aadhaar,
      'rankId': rankId,
      'isActive': isActive,
      'updatedBy': updatedBy,
    };
    final res = await http.put(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload));
    _ensureSuccess(res);
    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  void _ensureSuccess(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Request failed: ${res.statusCode} ${res.body}');
    }
  }
}
