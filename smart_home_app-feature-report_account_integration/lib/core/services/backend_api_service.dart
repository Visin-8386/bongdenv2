import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:smart_home_app/core/constants/app_config.dart';

class BackendApiService {
  BackendApiService._();

  static final BackendApiService instance = BackendApiService._();

  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _emailKey = 'user_email';

  final _secureStorage = const FlutterSecureStorage();

  String get baseUrl => AppConfig.apiBaseUrl;

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );

  bool _isUuid(String value) => _uuidRegex.hasMatch(value.trim());
  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  Future<void> setToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  Future<void> clearToken() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: _emailKey);
  }

  Map<String, String> _authHeaders(String? token) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<bool> isServerReachable() async {
    try {
      final response = await http
          .get(Uri.parse('${AppConfig.serverBaseUrl}/health'))
          .timeout(const Duration(seconds: 4));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // AUTH ENDPOINTS

  Future<Map<String, dynamic>?> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/users/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
              'fullName': fullName,
            }),
          )
          .timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 201) {
        if (data['token'] != null) {
          await setToken(data['token']);
          await _secureStorage.write(
            key: _userIdKey,
            value: data['user']['id'],
          );
          await _secureStorage.write(
            key: _emailKey,
            value: data['user']['email'],
          );
        }
        return data;
      }
      return data;
    } catch (e) {
      print('Error registering: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/users/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        if (data['token'] != null) {
          await setToken(data['token']);
          await _secureStorage.write(
            key: _userIdKey,
            value: data['user']['id'],
          );
          await _secureStorage.write(
            key: _emailKey,
            value: data['user']['email'],
          );
        }
        return data;
      }
      return data;
    } catch (e) {
      print('Error logging in: $e');
      return null;
    }
  }

  Future<void> logout() async {
    await clearToken();
  }

  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .get(
            Uri.parse('$baseUrl/users/profile'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching profile: $e');
      return null;
    }
  }

  // DEVICE ENDPOINTS

  Future<List<dynamic>> getDevices({String? homeId}) async {
    try {
      final token = await getToken();
      if (token == null) return [];

      String url = '$baseUrl/devices';
      if (homeId != null) {
        url += '?homeId=$homeId';
      }

      final response = await http
          .get(Uri.parse(url), headers: _authHeaders(token))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print('Error fetching devices: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getDevice(String deviceId) async {
    if (!_isUuid(deviceId)) {
      print('Skipping getDevice(): invalid UUID deviceId=$deviceId');
      return null;
    }

    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .get(
            Uri.parse('$baseUrl/devices/$deviceId'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching device: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getDeviceByUid(String deviceUid) async {
    try {
      final token = await getToken();

      final response = await http
          .get(
            Uri.parse('$baseUrl/devices/uid/${Uri.encodeComponent(deviceUid)}'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching device by UID: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getDeviceByIp(String ipAddress) async {
    try {
      final token = await getToken();

      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/devices/lookup/ip/${Uri.encodeComponent(ipAddress)}',
            ),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error fetching device by IP: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getRecentlySeenDevices({
    int limit = 5,
    int withinSec = 180,
  }) async {
    try {
      final token = await getToken();
      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/devices/recent/online?limit=$limit&withinSec=$withinSec',
            ),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data.whereType<Map<String, dynamic>>().toList();
      }
      return const [];
    } catch (e) {
      print('Error fetching recently seen devices: $e');
      return const [];
    }
  }

  Future<String?> resolveDeviceIp(String deviceUid) async {
    final device = await getDeviceByUid(deviceUid);
    final ip = device?['ip_address'];
    if (ip is String && ip.trim().isNotEmpty) {
      return ip.trim();
    }
    return null;
  }

  Future<Map<String, dynamic>?> createDevice({
    required String homeId,
    required String deviceUid,
    required String name,
    required String deviceType,
    String? roomName,
    String? ipAddress,
  }) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .post(
            Uri.parse('$baseUrl/devices'),
            headers: _authHeaders(token),
            body: jsonEncode({
              'homeId': homeId,
              'deviceUid': deviceUid,
              'name': name,
              'deviceType': deviceType,
              'roomName': roomName ?? '',
              'ipAddress': ipAddress,
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error creating device: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> updateDeviceState({
    required String deviceId,
    required bool stateOn,
    String source = 'app',
    String? note,
  }) async {
    if (!_isUuid(deviceId)) {
      print('Skipping updateDeviceState(): invalid UUID deviceId=$deviceId');
      return null;
    }

    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .put(
            Uri.parse('$baseUrl/devices/$deviceId/state'),
            headers: _authHeaders(token),
            body: jsonEncode({
              'stateOn': stateOn,
              'source': source,
              'note': note,
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error updating device state: $e');
      return null;
    }
  }

  Future<List<dynamic>> getDeviceHistory({
    required String deviceId,
    int limit = 100,
    int offset = 0,
  }) async {
    if (!_isUuid(deviceId)) {
      print('Skipping getDeviceHistory(): invalid UUID deviceId=$deviceId');
      return [];
    }

    try {
      final token = await getToken();
      if (token == null) return [];

      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/devices/$deviceId/history?limit=$limit&offset=$offset',
            ),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      print('Error fetching device history: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getDeviceAnomalies({
    required String deviceId,
    int windowMin = 5,
    int toggleThreshold = 4,
  }) async {
    if (!_isUuid(deviceId)) {
      print('Skipping getDeviceAnomalies(): invalid UUID deviceId=$deviceId');
      return null;
    }

    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/devices/$deviceId/anomalies?windowMin=$windowMin&toggleThreshold=$toggleThreshold',
            ),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error fetching anomalies: $e');
      return null;
    }
  }

  Future<bool> deleteDevice(String deviceId) async {
    if (!_isUuid(deviceId)) {
      print('Skipping deleteDevice(): invalid UUID deviceId=$deviceId');
      return false;
    }

    try {
      final token = await getToken();

      final response = await http
          .delete(
            Uri.parse('$baseUrl/devices/$deviceId'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200 || response.statusCode == 404;
    } catch (e) {
      print('Error deleting device: $e');
      return false;
    }
  }

  // HOME ENDPOINTS

  Future<List<dynamic>> getHomes() async {
    try {
      final token = await getToken();
      if (token == null) return [];

      final response = await http
          .get(Uri.parse('$baseUrl/homes'), headers: _authHeaders(token))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print('Error fetching homes: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getHome(String homeId) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .get(
            Uri.parse('$baseUrl/homes/$homeId'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching home: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> createHome({
    required String name,
    required String address,
  }) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .post(
            Uri.parse('$baseUrl/homes'),
            headers: _authHeaders(token),
            body: jsonEncode({'name': name, 'address': address}),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error creating home: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> updateHome({
    required String homeId,
    required String name,
    required String address,
  }) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .put(
            Uri.parse('$baseUrl/homes/$homeId'),
            headers: _authHeaders(token),
            body: jsonEncode({'name': name, 'address': address}),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error updating home: $e');
      return null;
    }
  }

  Future<bool> deleteHome(String homeId) async {
    try {
      final token = await getToken();
      if (token == null) return false;

      final response = await http
          .delete(
            Uri.parse('$baseUrl/homes/$homeId'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting home: $e');
      return false;
    }
  }

  // SCENE ENDPOINTS

  Future<List<dynamic>> getScenesByHome({required String homeId}) async {
    try {
      final token = await getToken();
      if (token == null) return [];

      final response = await http
          .get(
            Uri.parse('$baseUrl/scenes/home/$homeId'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print('Error fetching scenes: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> createScene({
    required String homeId,
    required String name,
    required String description,
    required List<Map<String, dynamic>> actions,
  }) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .post(
            Uri.parse('$baseUrl/scenes'),
            headers: _authHeaders(token),
            body: jsonEncode({
              'homeId': homeId,
              'name': name,
              'description': description,
              'actions': actions,
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error creating scene: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> triggerScene({required String sceneId}) async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http
          .post(
            Uri.parse('$baseUrl/scenes/$sceneId/trigger'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error triggering scene: $e');
      return null;
    }
  }

  Future<bool> deleteScene(String sceneId) async {
    try {
      final token = await getToken();
      if (token == null) return false;

      final response = await http
          .delete(
            Uri.parse('$baseUrl/scenes/$sceneId'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting scene: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> executeVoiceCommand({
    required String command,
    String? deviceId,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/voice/command'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'command': command, 'deviceId': deviceId}),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 || response.statusCode == 400) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error executing voice command: $e');
      return null;
    }
  }
}
