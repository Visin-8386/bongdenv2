import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:smart_home_app/core/constants/app_config.dart';

class Esp32LightApi {
  Esp32LightApi._();

  static final Esp32LightApi instance = Esp32LightApi._();

  static const Duration _requestTimeout = Duration(seconds: 3);
  static const Duration _connectTimeout = Duration(seconds: 2);
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(milliseconds: 200);

  bool _isNetworkUnreachable(Object error) {
    if (error is! SocketException) {
      return false;
    }

    final errno = error.osError?.errorCode;
    if (errno == 113 || errno == 65 || errno == 101) {
      return true;
    }

    final message = error.toString().toLowerCase();
    return message.contains('no route to host') ||
        message.contains('network is unreachable');
  }

  String get defaultHost => AppConfig.esp32Host;

  Uri _buildUri(String path, String host, [Map<String, String>? queryParameters]) {
    final normalizedHost = host.trim();
    if (normalizedHost.isEmpty) {
      throw const FormatException('ESP32 host is empty');
    }

    if (normalizedHost.startsWith('http://') || normalizedHost.startsWith('https://')) {
      final base = Uri.parse(normalizedHost);
      return base.replace(path: path, queryParameters: queryParameters);
    }
    return Uri(
      scheme: 'http',
      host: normalizedHost,
      path: path,
      queryParameters: queryParameters,
    );
  }

  Future<bool?> getLightState({
    String? hostOverride,
    int? maxRetries,
    Duration? requestTimeout,
    Duration? retryDelay,
  }) async {
    final host = (hostOverride ?? AppConfig.esp32Host).trim();
    if (host.isEmpty) {
      print('[ESP32] ERROR: Host is empty');
      return null;
    }

    final retries = maxRetries ?? _maxRetries;
    final effectiveRequestTimeout = requestTimeout ?? _requestTimeout;
    final effectiveRetryDelay = retryDelay ?? _retryDelay;

    for (int attempt = 0; attempt < retries; attempt++) {
      final client = HttpClient();
      client.connectionTimeout = _connectTimeout;
      try {
        print('[ESP32] GET /state attempt ${attempt + 1} to $host');
        final request = await client
            .getUrl(_buildUri('/state', host))
            .timeout(effectiveRequestTimeout);
        final response = await request.close().timeout(effectiveRequestTimeout);
        if (response.statusCode != 200) {
          print('[ESP32] ERROR: Status code ${response.statusCode}');
          continue;
        }
        final body = await utf8.decoder.bind(response).join();
        final dynamic decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic> && decoded['on'] is bool) {
          print('[ESP32] SUCCESS: Got state = ${decoded['on']}');
          return decoded['on'] as bool;
        }
        return null;
      } on TimeoutException {
        print('[ESP32] TIMEOUT on attempt ${attempt + 1}');
        if (attempt < retries - 1) await Future.delayed(effectiveRetryDelay);
      } catch (e) {
        print('[ESP32] ERROR on attempt ${attempt + 1}: $e');
        if (_isNetworkUnreachable(e)) {
          print('[ESP32] Network unreachable, stop retrying this request');
          return null;
        }
        if (attempt < retries - 1) await Future.delayed(effectiveRetryDelay);
      } finally {
        client.close(force: true);
      }
    }
    return null;
  }

  Future<bool> setLightState(bool on, {String? hostOverride}) async {
    final host = (hostOverride ?? AppConfig.esp32Host).trim();
    if (host.isEmpty) {
      print('[ESP32] ERROR: Host is empty when setting light to ${on ? 'ON' : 'OFF'}');
      return false;
    }

    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      final client = HttpClient();
      client.connectionTimeout = _connectTimeout;
      try {
        print('[ESP32] SET /light attempt ${attempt + 1} to $host: ${on ? 'ON' : 'OFF'}');
        final request = await client
            .getUrl(_buildUri('/light', host, {'on': on ? '1' : '0'}))
            .timeout(_requestTimeout);
        final response = await request.close().timeout(_requestTimeout);
        if (response.statusCode != 200) {
          print('[ESP32] ERROR: Status code ${response.statusCode}');
          continue;
        }

        final body = await utf8.decoder.bind(response).join();
        final dynamic decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic> && decoded['on'] is bool) {
          final matches = decoded['on'] == on;
          print('[ESP32] SUCCESS: Set state to ${on ? 'ON' : 'OFF'}, confirmed = $matches');
          return matches;
        }
        print('[ESP32] SUCCESS: Response ok (no confirmation)');
        return true;
      } on TimeoutException {
        print('[ESP32] TIMEOUT on attempt ${attempt + 1}');
        if (attempt < _maxRetries - 1) await Future.delayed(_retryDelay);
      } catch (e) {
        print('[ESP32] ERROR on attempt ${attempt + 1}: $e');
        if (_isNetworkUnreachable(e)) {
          print('[ESP32] Network unreachable, stop retrying this request');
          return false;
        }
        if (attempt < _maxRetries - 1) await Future.delayed(_retryDelay);
      } finally {
        client.close(force: true);
      }
    }
    print('[ESP32] FAILED after $_maxRetries attempts');
    return false;
  }

  Future<bool> requestProvisioningMode({String? hostOverride}) async {
    final host = (hostOverride ?? AppConfig.esp32Host).trim();
    if (host.isEmpty) {
      print('[ESP32] ERROR: Host is empty when requesting provisioning mode');
      return false;
    }

    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      final client = HttpClient();
      client.connectionTimeout = _connectTimeout;
      try {
        print('[ESP32] POST /provision/start attempt ${attempt + 1} to $host');
        final request = await client
            .postUrl(_buildUri('/provision/start', host))
            .timeout(_requestTimeout);
        request.headers.contentType = ContentType.json;
        final response = await request.close().timeout(_requestTimeout);
        if (response.statusCode != 200 && response.statusCode != 202) {
          print('[ESP32] ERROR: Status code ${response.statusCode}');
          continue;
        }

        final body = await utf8.decoder.bind(response).join();
        print('[ESP32] SUCCESS: Provisioning mode request accepted: $body');
        return true;
      } on TimeoutException {
        print('[ESP32] TIMEOUT on attempt ${attempt + 1} while requesting provisioning mode');
        if (attempt < _maxRetries - 1) await Future.delayed(_retryDelay);
      } catch (e) {
        print('[ESP32] ERROR on attempt ${attempt + 1} while requesting provisioning mode: $e');
        if (_isNetworkUnreachable(e)) {
          print('[ESP32] Network unreachable, stop retrying provisioning request');
          return false;
        }
        if (attempt < _maxRetries - 1) await Future.delayed(_retryDelay);
      } finally {
        client.close(force: true);
      }
    }

    print('[ESP32] FAILED after $_maxRetries attempts to request provisioning mode');
    return false;
  }
}
