import 'package:flutter/foundation.dart';
import 'package:smart_home_app/core/services/backend_api_service.dart';
import 'package:smart_home_app/core/services/esp32_light_api.dart';

class DeviceModel {
  final String id;
  final String name;
  String imagePath;
  final String deviceType;
  String? room;
  final String connectionType;
  String? ipAddress;
  bool isOn;
  DateTime? lastSeenAt;
  
  // Legacy fields for UI compatibility
  final String category;
  final double kwh;

  DeviceModel({
    required this.id,
    required this.name,
    this.imagePath = 'lib/shared/image/image.png',
    this.deviceType = 'light',
    this.room = 'Living Room',
    this.connectionType = 'Wi-Fi',
    this.ipAddress,
    this.isOn = false,
    this.lastSeenAt,
    this.category = 'Electrical',
    this.kwh = 0.0,
  });

  static String categoryFromDeviceType(String deviceType) {
    final normalizedType = deviceType.toLowerCase();
    if (normalizedType.contains('camera')) {
      return 'Cameras';
    }
    if (normalizedType.contains('light') || normalizedType.contains('lamp')) {
      return 'Lightning';
    }
    return 'Electrical';
  }

  static String imagePathFromDeviceType(String deviceType) {
    final normalizedType = deviceType.toLowerCase();
    if (normalizedType.contains('camera')) {
      return 'figma/50_Light_control device - smart v1 cctv.png';
    }
    if (normalizedType.contains('speaker')) {
      return 'lib/shared/image/loa.png';
    }
    if (normalizedType.contains('conditioner') || normalizedType.contains('ac')) {
      return 'lib/shared/image/may_lanh.png';
    }
    if (normalizedType.contains('wifi') || normalizedType.contains('router')) {
      return 'lib/shared/image/modem_wifi.png';
    }
    if (normalizedType.contains('light') || normalizedType.contains('lamp')) {
      return 'lib/shared/image/den.png';
    }
    return 'lib/shared/image/image.png';
  }

  factory DeviceModel.fromBackendJson(
    Map<String, dynamic> json, {
    String? fallbackImagePath,
    String? fallbackRoom,
    String? fallbackName,
  }) {
    final deviceType = (json['device_type'] ?? 'light').toString();
    return DeviceModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? fallbackName ?? 'Unknown Device').toString(),
      imagePath: fallbackImagePath ?? imagePathFromDeviceType(deviceType),
      deviceType: deviceType,
      room: (json['room_name'] ?? fallbackRoom ?? 'Living Room')?.toString(),
      ipAddress: json['ip_address'],
      isOn: json['state_on'] ?? false,
      lastSeenAt:
          json['last_seen_at'] != null ? DateTime.parse(json['last_seen_at']) : null,
      category: categoryFromDeviceType(deviceType),
    );
  }
}

class DeviceRepository {
  DeviceRepository._privateConstructor() {
    // Keep some legacy devices for UI demo until migration is complete
    _loadLegacyDemoData();
  }

  static final DeviceRepository instance = DeviceRepository._privateConstructor();

  final ValueNotifier<List<DeviceModel>> devicesNotifier = ValueNotifier([]);
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> errorNotifier = ValueNotifier(null);

  bool _isRequestInFlight = false;
  final Map<String, DateTime> _espPollBackoffUntil = <String, DateTime>{};
  final Set<String> _espSyncInFlightKeys = <String>{};
  final Map<String, DateTime> _espLastSyncAt = <String, DateTime>{};
  static const Duration _espMinSyncInterval = Duration(seconds: 4);
  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );

  bool _isUuid(String value) => _uuidRegex.hasMatch(value.trim());

  void _loadLegacyDemoData() {
    // Keep demo data for UI until Backend provides real devices
    devicesNotifier.value = [
      DeviceModel(
        id: '1',
        name: 'Smart Lamp',
        imagePath: 'lib/shared/image/den.png',
        category: 'Lightning',
        room: 'Living Room',
        connectionType: 'Wi-Fi',
        isOn: true,
        kwh: 14.5,
        deviceType: 'lamp',
      ),
      DeviceModel(
        id: '2',
        name: 'Smart V1 CCTV',
        imagePath: 'figma/50_Light_control device - smart v1 cctv.png',
        category: 'Cameras',
        room: 'Living Room',
        connectionType: 'Wi-Fi',
        isOn: true,
        deviceType: 'camera',
      ),
    ];
  }

  Future<void> loadDevicesForHome(String homeId) async {
    if (isLoadingNotifier.value) return;

    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final devices =
          await BackendApiService.instance.getDevices(homeId: homeId);
      if (devices.isNotEmpty) {
        devicesNotifier.value = _dedupeDevicesByIp(
          devices
              .map((d) => DeviceModel.fromBackendJson(d as Map<String, dynamic>))
              .toList(),
        );
      } else {
        devicesNotifier.value = [];
      }
    } catch (e) {
      errorNotifier.value = 'Failed to load devices: $e';
      print('Error loading devices: $e');
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  Future<void> loadAllDevices() async {
    if (isLoadingNotifier.value) return;

    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final devices = await BackendApiService.instance.getDevices();
      if (devices.isNotEmpty) {
        devicesNotifier.value = _dedupeDevicesByIp(
          devices
              .map((d) => DeviceModel.fromBackendJson(d as Map<String, dynamic>))
              .toList(),
        );
      } else {
        devicesNotifier.value = [];
      }
    } catch (e) {
      errorNotifier.value = 'Failed to load devices: $e';
      print('Error loading devices: $e');
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  DeviceModel? _findById(String id) {
    for (final device in devicesNotifier.value) {
      if (device.id == id) {
        return device;
      }
    }
    return null;
  }

  List<DeviceModel> _dedupeDevicesByIp(List<DeviceModel> devices) {
    final seenKeys = <String>{};
    final dedupedDevices = <DeviceModel>[];

    for (final device in devices) {
      final host = device.ipAddress?.trim();
      final uniqueKey = (host == null || host.isEmpty) ? 'id:${device.id}' : 'ip:$host';
      if (seenKeys.add(uniqueKey)) {
        dedupedDevices.add(device);
      }
    }

    return dedupedDevices;
  }

  DeviceModel upsertDeviceFromBackendJson(
    Map<String, dynamic> json, {
    String? fallbackImagePath,
    String? fallbackRoom,
    String? fallbackName,
  }) {
    final nextDevice = DeviceModel.fromBackendJson(
      json,
      fallbackImagePath: fallbackImagePath,
      fallbackRoom: fallbackRoom,
      fallbackName: fallbackName,
    );

    final devices = [...devicesNotifier.value];
    final existingIndex = devices.indexWhere((device) => device.id == nextDevice.id);

    if (existingIndex >= 0) {
      final existing = devices[existingIndex];
      devices[existingIndex] = DeviceModel(
        id: nextDevice.id,
        name: nextDevice.name,
        imagePath: nextDevice.imagePath,
        deviceType: nextDevice.deviceType,
        room: nextDevice.room ?? existing.room,
        connectionType: existing.connectionType,
        ipAddress: nextDevice.ipAddress ?? existing.ipAddress,
        isOn: nextDevice.isOn,
        lastSeenAt: nextDevice.lastSeenAt ?? existing.lastSeenAt,
        category: nextDevice.category,
        kwh: existing.kwh,
      );
    } else {
      devices.insert(0, nextDevice);
    }

    devicesNotifier.value = devices;
    return existingIndex >= 0 ? devices[existingIndex] : nextDevice;
  }

  Future<bool> setDeviceState(
    String id,
    bool isOn, {
    String source = 'app',
    String? note,
  }) async {
    final device = _findById(id);
    if (device == null) {
      return false;
    }

    var host = device.ipAddress?.trim();
    if (host == null || host.isEmpty) {
      print('[DeviceRepo] ERROR: No IP address for device $id');
      return false;
    }

    if (_isRequestInFlight) {
      return false;
    }

    _isRequestInFlight = true;
    try {
      print('[DeviceRepo] Attempting to set state: host=$host, isOn=$isOn');
      var reached = await Esp32LightApi.instance.setLightState(
        isOn,
        hostOverride: host,
      );

      if (!reached) {
        print('[DeviceRepo] First attempt failed, attempting IP refresh from backend');
        // Try refreshing IP from backend
        if (_isUuid(id)) {
          final backendDevice = await BackendApiService.instance.getDevice(id);
          if (backendDevice != null && backendDevice['ip_address'] != null) {
            final newHost = (backendDevice['ip_address'] as String).trim();
            if (newHost != host && newHost.isNotEmpty) {
              print('[DeviceRepo] IP updated from backend: $host -> $newHost');
              device.ipAddress = newHost;
              host = newHost;
              // Retry with new IP
              reached = await Esp32LightApi.instance.setLightState(
                isOn,
                hostOverride: host,
              );
            }
          }
        }
      }

      if (!reached) {
        return false;
      }

      final result = _isUuid(id)
          ? await BackendApiService.instance.updateDeviceState(
              deviceId: id,
              stateOn: isOn,
              source: source,
              note: note,
            )
          : null;

      device.isOn = isOn;
      if (result != null) {
        device.lastSeenAt = device.lastSeenAt;
      }
      devicesNotifier.value = [...devicesNotifier.value];
      return true;
    } catch (e) {
      errorNotifier.value = 'Failed to update device state: $e';
      print('Error setting device state: $e');
      return false;
    } finally {
      _isRequestInFlight = false;
    }
  }

  Future<void> syncDevicePowerFromEsp(String id) async {
    if (_isRequestInFlight) {
      return;
    }

    final device = _findById(id);
    if (device == null) {
      return;
    }

    final host = device.ipAddress?.trim();
    if (host == null || host.isEmpty) {
      return;
    }

    final backoffKey = '${device.id}@$host';
    final now = DateTime.now();

    final lastSyncAt = _espLastSyncAt[backoffKey];
    if (lastSyncAt != null && now.difference(lastSyncAt) < _espMinSyncInterval) {
      return;
    }

    if (_espSyncInFlightKeys.contains(backoffKey)) {
      return;
    }

    final blockedUntil = _espPollBackoffUntil[backoffKey];
    if (blockedUntil != null && now.isBefore(blockedUntil)) {
      return;
    }

    _espSyncInFlightKeys.add(backoffKey);
    _espLastSyncAt[backoffKey] = now;
    try {
      final remoteState = await Esp32LightApi.instance.getLightState(
        hostOverride: host,
        maxRetries: 1,
      );
      if (remoteState == null) {
        _espPollBackoffUntil[backoffKey] = now.add(const Duration(seconds: 20));
        return;
      }

      _espPollBackoffUntil.remove(backoffKey);
      if (remoteState == device.isOn) {
        return;
      }

      device.isOn = remoteState;
      devicesNotifier.value = [...devicesNotifier.value];

      // Best-effort backend state sync for consistency; ignore failures.
      if (_isUuid(id)) {
        await BackendApiService.instance.updateDeviceState(
          deviceId: id,
          stateOn: remoteState,
          source: 'esp_sync',
          note: 'State synchronized from physical switch/ESP polling',
        );
      }
    } catch (_) {
      // Ignore polling errors; next cycle will retry.
    } finally {
      _espSyncInFlightKeys.remove(backoffKey);
    }
  }

  Future<bool> toggleDevice(String id) async {
    final device = _findById(id);
    if (device == null) {
      return false;
    }
    return setDeviceState(
      id,
      !device.isOn,
      source: 'app_toggle',
      note: 'Toggled from device card',
    );
  }

  Future<void> refreshDeviceState(String id) async {
    if (!_isUuid(id)) {
      return;
    }

    try {
      final device = await BackendApiService.instance.getDevice(id);
      if (device != null) {
        final updatedDevice = _findById(id);
        if (updatedDevice != null) {
          updatedDevice.isOn = device['state_on'] ?? false;
          updatedDevice.lastSeenAt = device['last_seen_at'] != null
              ? DateTime.parse(device['last_seen_at'])
              : null;
          devicesNotifier.value = [...devicesNotifier.value];
        }
      }
    } catch (e) {
      print('Error refreshing device state: $e');
    }
  }

  // Legacy method for UI compatibility
  DeviceModel addDevice({
    required String name,
    required String imagePath,
    String category = 'Electrical',
    String room = 'Living Room',
    String connectionType = 'Wi-Fi',
    String? ipAddress,
  }) {
    final newDevice = DeviceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      imagePath: imagePath,
      category: category,
      room: room,
      connectionType: connectionType,
      ipAddress: ipAddress,
      isOn: true,
      deviceType: 'light',
    );
    devicesNotifier.value = [...devicesNotifier.value, newDevice];
    return newDevice;
  }

  Future<bool> createDeviceFromBackend({
    required String homeId,
    required String deviceUid,
    required String name,
    required String deviceType,
    String? room,
    String? ipAddress,
  }) async {
    try {
      final result = await BackendApiService.instance.createDevice(
        homeId: homeId,
        deviceUid: deviceUid,
        name: name,
        deviceType: deviceType,
        roomName: room,
        ipAddress: ipAddress,
      );

      if (result != null) {
        final newDevice = DeviceModel.fromBackendJson(result);
        devicesNotifier.value = [...devicesNotifier.value, newDevice];
        return true;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to create device: $e';
      print('Error creating device: $e');
      return false;
    }
  }

  Future<bool> deleteDevice(String id) async {
    if (!_isUuid(id)) {
      devicesNotifier.value = devicesNotifier.value.where((d) => d.id != id).toList();
      return true;
    }

    try {
      final success =
          await BackendApiService.instance.deleteDevice(id);

      if (success) {
        devicesNotifier.value =
            devicesNotifier.value.where((d) => d.id != id).toList();
        return true;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to delete device: $e';
      print('Error deleting device: $e');
      return false;
    }
  }

  Future<List<dynamic>> getDeviceHistory(String deviceId) async {
    if (!_isUuid(deviceId)) {
      return [];
    }

    try {
      return await BackendApiService.instance
          .getDeviceHistory(deviceId: deviceId);
    } catch (e) {
      print('Error fetching device history: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getDeviceAnomalies(
    String deviceId, {
    int windowMin = 5,
    int toggleThreshold = 4,
  }) async {
    if (!_isUuid(deviceId)) {
      return null;
    }

    try {
      return await BackendApiService.instance.getDeviceAnomalies(
        deviceId: deviceId,
        windowMin: windowMin,
        toggleThreshold: toggleThreshold,
      );
    } catch (e) {
      print('Error fetching device anomalies: $e');
      return null;
    }
  }

  Future<void> syncEsp32LightState() async {
    // Legacy compatibility - now syncs all devices
    await loadAllDevices();
  }

  void removeAll() {
    devicesNotifier.value = [];
  }

  void clear() {
    devicesNotifier.value = [];
    errorNotifier.value = null;
  }
}
