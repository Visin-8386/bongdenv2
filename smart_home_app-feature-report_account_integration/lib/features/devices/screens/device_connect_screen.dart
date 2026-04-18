import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/core/repositories/simple_device_repository.dart';
import 'package:smart_home_app/core/services/backend_api_service.dart';
import 'package:smart_home_app/core/services/esp32_light_api.dart';
import 'package:smart_home_app/core/services/esp_ble_provisioning_service.dart';
import 'package:smart_home_app/features/devices/models/provisioning_payload.dart';
import 'package:smart_home_app/features/devices/models/wifi_qr_payload.dart';
import 'package:smart_home_app/features/devices/screens/device_success_screen.dart';
import 'package:smart_home_app/features/devices/screens/scan_wifi_qr_screen.dart';

class DeviceConnectScreen extends StatefulWidget {
  final String deviceName;
  final String deviceImage;
  final String deviceCategory;
  final String deviceRoom;
  final String deviceConnectionType;
  final String? provisioningPayloadRaw;
  final String? setupCode;
  final String? existingDeviceId;

  const DeviceConnectScreen({
    super.key,
    required this.deviceName,
    required this.deviceImage,
    this.deviceCategory = 'Electrical',
    this.deviceRoom = 'Living Room',
    this.deviceConnectionType = 'Wi-Fi',
    this.provisioningPayloadRaw,
    this.setupCode,
    this.existingDeviceId,
  });

  @override
  State<DeviceConnectScreen> createState() => _DeviceConnectScreenState();
}

class _DeviceConnectScreenState extends State<DeviceConnectScreen> {
  static const Duration _bleScanTimeout = Duration(seconds: 20);
  static const Duration _bleFallbackScanTimeout = Duration(seconds: 8);
  static const Duration _provisionTimeout = Duration(seconds: 90);
  static const Duration _provisionRetryDelay = Duration(seconds: 2);
  static const int _maxProvisionAttempts = 2;
  static const Duration _deviceOnlineTimeout = Duration(seconds: 18);

  double _progress = 0.0;
  bool _isConnecting = false;
  String _statusText =
      'Enter Wi-Fi SSID/password. IP is optional and only needed for manual fallback.';
  String? _errorText;
  bool _showManualHostInput = false;
  ProvisioningPayload? _payload;
  late final TextEditingController _hostController;
  final TextEditingController _ssidController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _hostController = TextEditingController();
    if (widget.provisioningPayloadRaw != null) {
      try {
        _payload = ProvisioningPayload.fromQrRaw(
          widget.provisioningPayloadRaw!,
        );
      } on FormatException {
        _errorText = 'Invalid provisioning QR data.';
      }
    }
  }

  @override
  void dispose() {
    _hostController.dispose();
    _ssidController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _updateProgress({
    required double progress,
    required String statusText,
    bool? isConnecting,
    String? errorText,
  }) {
    if (!mounted) {
      return;
    }

    setState(() {
      _progress = progress;
      _statusText = statusText;
      if (isConnecting != null) {
        _isConnecting = isConnecting;
      }
      _errorText = errorText;
    });
  }

  List<String> _buildBleScanPrefixes(String deviceName) {
    final raw = deviceName.trim();
    final compact = raw.replaceAll(RegExp(r'\s+'), ' ');
    final firstToken = compact.split(RegExp(r'[\s_-]+')).firstOrNull ?? '';

    final candidates = <String>[
      compact,
      compact.replaceAll(' ', '_'),
      compact.replaceAll(' ', '-'),
      compact.replaceAll(' ', ''),
      if (firstToken.length >= 4 && firstToken.toLowerCase() != 'prov')
        firstToken,
    ];

    final unique = <String>[];
    final seen = <String>{};
    for (final candidate in candidates) {
      final normalized = candidate.trim();
      if (normalized.isEmpty) {
        continue;
      }
      final key = normalized.toLowerCase();
      if (seen.add(key)) {
        unique.add(normalized);
      }
    }
    return unique;
  }

  String? _pickBestBleName(List<String> scanned, String expectedName) {
    if (scanned.isEmpty) {
      return null;
    }

    final normalizedExpected = expectedName.toLowerCase().replaceAll(
      RegExp(r'[\s_-]+'),
      '',
    );
    for (final name in scanned) {
      final normalizedName = name.toLowerCase().replaceAll(
        RegExp(r'[\s_-]+'),
        '',
      );
      if (normalizedName == normalizedExpected) {
        return name;
      }
    }

    final expected = expectedName.toLowerCase();
    for (final name in scanned) {
      final lowered = name.toLowerCase();
      final normalizedName = lowered.replaceAll(RegExp(r'[\s_-]+'), '');
      if (normalizedName.contains(normalizedExpected) ||
          normalizedExpected.contains(normalizedName) ||
          lowered.contains(expected)) {
        return name;
      }
    }

    return null;
  }

  Future<void> _scanWifiQr() async {
    if (_isConnecting) {
      return;
    }

    final payload = await Navigator.push<WifiQrPayload>(
      context,
      MaterialPageRoute(builder: (_) => const ScanWifiQrScreen()),
    );

    if (!mounted || payload == null) {
      return;
    }

    setState(() {
      _ssidController.text = payload.ssid;
      _passController.text = payload.password;
      _showManualHostInput = true;
      _errorText = null;
    });

    _updateProgress(
      progress: 0.12,
      statusText: 'Wi-Fi QR scanned. SSID/password filled from QR.',
      isConnecting: false,
    );
  }

  Future<void> _startConnecting() async {
    if (_isConnecting) {
      return;
    }

    final manualHost = _hostController.text.trim();
    final ssid = _ssidController.text.trim();
    final passphrase = _passController.text;

    if (ssid.isEmpty) {
      _updateProgress(
        progress: 0.0,
        statusText: _statusText,
        errorText: 'Wi-Fi SSID is required.',
      );
      return;
    }

    if (passphrase.isNotEmpty && passphrase.length < 8) {
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        errorText:
            'Wi-Fi password is too short. Use at least 8 characters (or leave empty for open networks).',
      );
      return;
    }

    _updateProgress(
      progress: 0.06,
      statusText: 'Validating provisioning data...',
      isConnecting: true,
      errorText: null,
    );

    if (_payload == null &&
        (widget.setupCode == null || widget.setupCode!.trim().isEmpty)) {
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        isConnecting: false,
        errorText: 'Missing provisioning QR or setup code.',
      );
      return;
    }

    if (_payload != null) {
      _updateProgress(
        progress: 0.18,
        statusText: 'QR payload parsed (${_payload!.transport.toUpperCase()}).',
        isConnecting: true,
      );
    } else {
      _updateProgress(
        progress: 0.18,
        statusText: 'Setup code accepted.',
        isConnecting: true,
      );
    }

    final deviceName = _payload?.name ?? widget.deviceName;
    final proofOfPossession = _payload?.pop ?? (widget.setupCode ?? '').trim();

    if (proofOfPossession.isEmpty) {
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        isConnecting: false,
        errorText: 'Missing Proof of Possession (PoP).',
      );
      return;
    }

    _updateProgress(
      progress: 0.3,
      statusText: 'Scanning BLE device "$deviceName"...',
      isConnecting: true,
    );

    late String bleTargetName;
    try {
      final prefixes = _buildBleScanPrefixes(deviceName);
      final scannedSet = <String>{};

      final initialScan = await EspBleProvisioningService.instance
          .scanBleDevices(prefix: prefixes.first)
          .timeout(_bleScanTimeout);
      scannedSet.addAll(initialScan);

      if (scannedSet.isEmpty && prefixes.length > 1) {
        for (final fallbackPrefix in prefixes.skip(1)) {
          _updateProgress(
            progress: 0.34,
            statusText: 'Trying BLE scan with fallback "$fallbackPrefix"...',
            isConnecting: true,
          );
          final fallbackScan = await EspBleProvisioningService.instance
              .scanBleDevices(prefix: fallbackPrefix)
              .timeout(_bleFallbackScanTimeout);
          scannedSet.addAll(fallbackScan);
          if (scannedSet.isNotEmpty) {
            break;
          }
        }
      }

      final scanned = scannedSet.toList();
      if (scanned.isEmpty) {
        _updateProgress(
          progress: 0.0,
          statusText: 'Enter Wi-Fi credentials, then start provisioning.',
          isConnecting: false,
          errorText:
              'Cannot find BLE device "$deviceName". Ensure the device is in provisioning mode, keep phone within 1-2m, then retry.',
        );
        return;
      }

      final matchedBleName = _pickBestBleName(scanned, deviceName);
      if (matchedBleName == null) {
        _updateProgress(
          progress: 0.0,
          statusText: 'Enter Wi-Fi credentials, then start provisioning.',
          isConnecting: false,
          errorText:
              'Found nearby BLE devices, but none match "$deviceName" from QR. Please reset the correct device to provisioning mode and retry.',
        );
        return;
      }
      bleTargetName = matchedBleName;

      if (bleTargetName.toLowerCase() != deviceName.toLowerCase()) {
        _updateProgress(
          progress: 0.4,
          statusText:
              'Found BLE device "$bleTargetName". Continuing provisioning...',
          isConnecting: true,
        );
      }
    } on TimeoutException {
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        isConnecting: false,
        errorText:
            'BLE scan timed out. Bring the phone closer to the device and retry.',
      );
      return;
    } catch (_) {
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        isConnecting: false,
        errorText: 'BLE scan failed. Check Bluetooth/location permissions.',
      );
      return;
    }

    _updateProgress(
      progress: 0.48,
      statusText:
          'Sending Wi-Fi credentials to ESP32... this can take up to a minute.',
      isConnecting: true,
    );

    bool provisioned = false;
    bool timedOut = false;
    Object? lastProvisionError;

    for (var attempt = 1; attempt <= _maxProvisionAttempts; attempt++) {
      try {
        if (attempt > 1) {
          _updateProgress(
            progress: 0.5,
            statusText:
                'Provisioning retry $attempt/$_maxProvisionAttempts... keep phone close to the device.',
            isConnecting: true,
          );
          await Future.delayed(_provisionRetryDelay);
        }

        provisioned = await EspBleProvisioningService.instance
            .provisionWifi(
              deviceName: bleTargetName,
              proofOfPossession: proofOfPossession,
              ssid: ssid,
              passphrase: passphrase,
            )
            .timeout(_provisionTimeout);

        if (provisioned) {
          break;
        }
      } on TimeoutException catch (e) {
        timedOut = true;
        lastProvisionError = e;
      } catch (e) {
        lastProvisionError = e;
      }
    }

    if (!mounted) {
      return;
    }

    if (!provisioned) {
      final detail = lastProvisionError?.toString();
      final hasDetail = detail != null && detail.trim().isNotEmpty;
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        isConnecting: false,
        errorText: timedOut
            ? 'Provisioning timed out. Keep phone within 1-2m, re-enter correct PoP, and ensure ESP32 is still in provisioning mode.'
            : hasDetail
            ? 'Provisioning failed: $detail'
            : 'Provisioning failed. Check PoP, SSID/password, and BLE stability.',
      );
      return;
    }

    _updateProgress(
      progress: 0.72,
      statusText: manualHost.isNotEmpty
          ? 'Checking if device is reachable on $manualHost...'
          : 'Resolving device IP from server...',
      isConnecting: true,
    );

    final resolvedHost = await _resolveDeviceHost(
      manualHost: manualHost,
      deviceLookupHint: deviceName,
    );
    if (!mounted) {
      return;
    }

    if (resolvedHost == null) {
      if (mounted) {
        setState(() {
          _showManualHostInput = true;
        });
      }
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        isConnecting: false,
        errorText:
            'Provisioned successfully, but app cannot determine device IP. Enter Device Host/IP manually (optional fallback) and retry.',
      );
      return;
    }

    final reachable = await _waitForDeviceOnline(resolvedHost);
    if (!mounted) {
      return;
    }

    if (!reachable) {
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        isConnecting: false,
        errorText:
            'Provisioned, but device is not reachable yet at $resolvedHost. Make sure the phone and ESP32 are on the same network.',
      );
      return;
    }

    _updateProgress(
      progress: 1.0,
      statusText: 'Provisioning complete. Finalizing device with backend...',
      isConnecting: true,
    );

    final backendDevice = await _resolveBackendDeviceRecord(
      host: resolvedHost,
      deviceLookupHint: deviceName,
    );

    if (!mounted) {
      return;
    }

    if (backendDevice == null) {
      _updateProgress(
        progress: 0.0,
        statusText: 'Enter Wi-Fi credentials, then start provisioning.',
        isConnecting: false,
        errorText:
            'Device is online, but server has not registered it yet. Wait a few seconds and retry so the app can get the backend UUID.',
      );
      return;
    }

    final createdDevice = DeviceRepository.instance.upsertDeviceFromBackendJson(
      backendDevice,
      fallbackImagePath: widget.deviceImage,
      fallbackRoom: widget.deviceRoom,
      fallbackName: widget.deviceName,
    );
    await SimpleDeviceRepository.instance.loadDevices();

    if (!mounted) {
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DeviceSuccessScreen(
          deviceName: widget.deviceName,
          deviceImage: widget.deviceImage,
          deviceId: createdDevice.id,
        ),
      ),
    );
  }

  Future<String?> _resolveDeviceHost({
    required String manualHost,
    required String deviceLookupHint,
  }) async {
    if (manualHost.isNotEmpty) {
      return manualHost;
    }

    for (var attempt = 0; attempt < 6; attempt++) {
      if (!mounted) {
        return null;
      }

      if (widget.existingDeviceId != null &&
          widget.existingDeviceId!.trim().isNotEmpty) {
        final knownDevice = await BackendApiService.instance.getDevice(
          widget.existingDeviceId!.trim(),
        );
        final knownIp = knownDevice?['ip_address'];
        if (knownIp is String && knownIp.trim().isNotEmpty) {
          _hostController.text = knownIp.trim();
          _updateProgress(
            progress: 0.78,
            statusText:
                'Resolved device IP from existing backend device record: ${knownIp.trim()}',
            isConnecting: true,
          );
          return knownIp.trim();
        }
      }

      final ip = await BackendApiService.instance.resolveDeviceIp(
        deviceLookupHint,
      );
      if (ip != null && ip.isNotEmpty) {
        _hostController.text = ip;
        _updateProgress(
          progress: 0.78,
          statusText: 'Resolved device IP from server by device UID: $ip',
          isConnecting: true,
        );
        return ip;
      }

      final recentDevices = await BackendApiService.instance
          .getRecentlySeenDevices(limit: 3, withinSec: 120);
      for (final device in recentDevices) {
        final recentIp = device['ip_address'];
        if (recentIp is String && recentIp.trim().isNotEmpty) {
          _hostController.text = recentIp.trim();
          _updateProgress(
            progress: 0.78,
            statusText:
                'Resolved device IP from recent server heartbeat: ${recentIp.trim()}',
            isConnecting: true,
          );
          return recentIp.trim();
        }
      }

      _updateProgress(
        progress: 0.72 + ((attempt + 1) * 0.01),
        statusText:
            'Waiting for server to receive device IP... (${attempt + 1}/6)',
        isConnecting: true,
      );
      await Future.delayed(const Duration(seconds: 2));
    }

    return null;
  }

  Future<Map<String, dynamic>?> _resolveBackendDeviceRecord({
    required String host,
    required String deviceLookupHint,
  }) async {
    for (var attempt = 0; attempt < 6; attempt++) {
      if (!mounted) {
        return null;
      }

      if (widget.existingDeviceId != null &&
          widget.existingDeviceId!.trim().isNotEmpty) {
        final currentDevice = await BackendApiService.instance.getDevice(
          widget.existingDeviceId!.trim(),
        );
        if (currentDevice != null) {
          final currentIp = currentDevice['ip_address'];
          if (currentIp is String && currentIp.trim().isNotEmpty) {
            _updateProgress(
              progress: 0.98,
              statusText:
                  'Linked to existing backend device and refreshed IP to ${currentIp.trim()}.',
              isConnecting: true,
            );
            return currentDevice;
          }
        }
      }

      final byIp = await BackendApiService.instance.getDeviceByIp(host);
      if (byIp != null) {
        _updateProgress(
          progress: 1.0,
          statusText: 'Linked device to backend record at $host.',
          isConnecting: true,
        );
        return byIp;
      }

      final byUid = await BackendApiService.instance.getDeviceByUid(
        deviceLookupHint,
      );
      if (byUid != null) {
        _updateProgress(
          progress: 0.96,
          statusText: 'Linked device to backend record by device UID.',
          isConnecting: true,
        );
        return byUid;
      }

      final recentDevices = await BackendApiService.instance
          .getRecentlySeenDevices(limit: 5, withinSec: 180);
      for (final device in recentDevices) {
        final ipAddress = device['ip_address'];
        if (ipAddress is String && ipAddress.trim() == host) {
          _updateProgress(
            progress: 0.96,
            statusText:
                'Linked device to backend record from recent heartbeat.',
            isConnecting: true,
          );
          return device;
        }
      }

      _updateProgress(
        progress: 0.90 + ((attempt + 1) * 0.01),
        statusText:
            'Waiting for backend to expose the new device record... (${attempt + 1}/6)',
        isConnecting: true,
      );
      await Future.delayed(const Duration(seconds: 2));
    }

    return null;
  }

  Future<bool> _waitForDeviceOnline(String host) async {
    for (var attempt = 0; attempt < 8; attempt++) {
      if (!mounted) {
        return false;
      }

      final state = await Esp32LightApi.instance
          .getLightState(hostOverride: host)
          .timeout(_deviceOnlineTimeout, onTimeout: () => null);
      if (state != null) {
        return true;
      }

      _updateProgress(
        progress: 0.5 + ((attempt + 1) * 0.05).clamp(0.0, 0.35),
        statusText: 'Waiting for device to come online... (${attempt + 1}/8)',
        isConnecting: true,
      );
      await Future.delayed(const Duration(seconds: 2));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Connect to Device',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Provisioning Device',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF191919),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _statusText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_showManualHostInput) ...[
                      TextField(
                        controller: _hostController,
                        enabled: !_isConnecting,
                        decoration: InputDecoration(
                          labelText: 'Device Host/IP (Optional)',
                          hintText: 'e.g. 192.168.1.50',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _isConnecting
                            ? null
                            : () {
                                setState(() {
                                  _showManualHostInput = !_showManualHostInput;
                                });
                              },
                        icon: Icon(
                          _showManualHostInput
                              ? Icons.expand_less
                              : Icons.expand_more,
                        ),
                        label: Text(
                          _showManualHostInput
                              ? 'Hide manual Device Host/IP'
                              : 'Use manual Device Host/IP (advanced)',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _ssidController,
                      enabled: !_isConnecting,
                      decoration: InputDecoration(
                        labelText: 'Wi-Fi SSID',
                        hintText: 'Home Wi-Fi name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passController,
                      enabled: !_isConnecting,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Wi-Fi Password',
                        hintText: 'Wi-Fi password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _isConnecting ? null : _scanWifiQr,
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        label: const Text('Scan Wi-Fi QR to fill fields'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Normally you only need Wi-Fi SSID/password. IP is auto-resolved after BLE provisioning.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    if (_payload != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'QR: ${_payload!.name} | transport: ${_payload!.transport}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ],
                    if (widget.setupCode != null &&
                        widget.setupCode!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Setup code: ${widget.setupCode}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ],
                    if (_errorText != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorText!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    SizedBox(
                      width: 260,
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 260,
                            height: 260,
                            child: CircularProgressIndicator(
                              value: _progress,
                              strokeWidth: 8,
                              backgroundColor: const Color(0xFFF0F2FF),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF3F54DE),
                              ),
                            ),
                          ),
                          Container(
                            width: 230,
                            height: 230,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFF9FAFB),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                widget.deviceImage,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      '${(_progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF3F54DE),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_isConnecting)
                          ElevatedButton(
                            onPressed: _startConnecting,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3F54DE),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                            child: const Text('Retry Connection'),
                          )
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Provisioning is done directly in this app via BLE.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
