import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:smart_home_app/core/constants/app_config.dart';

class SimpleDeviceService {
  SimpleDeviceService._();

  static final SimpleDeviceService instance = SimpleDeviceService._();

  Future<List<dynamic>> getAllDevices() async {
    try {
      final response = await http
          .get(Uri.parse('${AppConfig.apiBaseUrl}/devices'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
      print('Error: ${response.statusCode}');
      return [];
    } catch (e) {
      print('Error fetching devices: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getDevice(String deviceId) async {
    try {
      final response = await http
          .get(Uri.parse('${AppConfig.apiBaseUrl}/devices/$deviceId'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error fetching device: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> toggleDeviceState(String deviceId, bool isOn) async {
    try {
      final response = await http
          .put(
            Uri.parse('${AppConfig.apiBaseUrl}/devices/$deviceId/state'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'stateOn': isOn}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      print('Error: ${response.statusCode} - ${response.body}');
      return null;
    } catch (e) {
      print('Error toggling device: $e');
      return null;
    }
  }
}
