import 'package:flutter/foundation.dart';
import 'package:smart_home_app/core/services/backend_api_service.dart';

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
  });

  factory DeviceModel.fromBackendJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Device',
      deviceType: json['device_type'] ?? 'light',
      room: json['room_name'],
      ipAddress: json['ip_address'],
      isOn: json['state_on'] ?? false,
      lastSeenAt:
          json['last_seen_at'] != null ? DateTime.parse(json['last_seen_at']) : null,
    );
  }
}

class DeviceRepository {
  DeviceRepository._privateConstructor();

  static final DeviceRepository instance = DeviceRepository._privateConstructor();

  final ValueNotifier<List<DeviceModel>> devicesNotifier = ValueNotifier([]);
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> errorNotifier = ValueNotifier(null);

  bool _isRequestInFlight = false;

  Future<void> loadDevicesForHome(String homeId) async {
    if (isLoadingNotifier.value) return;

    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final devices =
          await BackendApiService.instance.getDevices(homeId: homeId);
      devicesNotifier.value = devices
          .map((d) => DeviceModel.fromBackendJson(d as Map<String, dynamic>))
          .toList();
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
      devicesNotifier.value = devices
          .map((d) => DeviceModel.fromBackendJson(d as Map<String, dynamic>))
          .toList();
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

  Future<bool> setDeviceState(String id, bool isOn) async {
    final device = _findById(id);
    if (device == null) {
      return false;
    }

    if (_isRequestInFlight) {
      return false;
    }

    _isRequestInFlight = true;
    try {
      final result = await BackendApiService.instance
          .updateDeviceState(deviceId: id, stateOn: isOn);

      if (result != null) {
        device.isOn = isOn;
        devicesNotifier.value = [...devicesNotifier.value];
        return true;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to update device state: $e';
      print('Error setting device state: $e');
      return false;
    } finally {
      _isRequestInFlight = false;
    }
  }

  Future<bool> toggleDevice(String id) async {
    final device = _findById(id);
    if (device == null) {
      return false;
    }
    return setDeviceState(id, !device.isOn);
  }

  Future<void> refreshDeviceState(String id) async {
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

  Future<bool> createDevice({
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
    try {
      return await BackendApiService.instance
          .getDeviceHistory(deviceId: deviceId);
    } catch (e) {
      print('Error fetching device history: $e');
      return [];
    }
  }

  void removeAll() {
    devicesNotifier.value = [];
  }

  void clear() {
    devicesNotifier.value = [];
    errorNotifier.value = null;
  }
}
