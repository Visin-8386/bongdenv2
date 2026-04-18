import 'package:flutter/foundation.dart';
import 'package:smart_home_app/core/services/esp32_light_api.dart';
import 'package:smart_home_app/core/services/simple_device_service.dart';

class SimpleDeviceModel {
  final String id;
  final String name;
  String deviceType;
  String? roomName;
  bool stateOn;
  String? ipAddress;
  DateTime? lastSeenAt;
  DateTime? updatedAt;
  
  // UI compatibility fields
  String get room => roomName ?? 'Unknown';
  String get category => _mapDeviceTypeToCategory(deviceType);
  String get imagePath => 'lib/shared/image/image.png';
  bool get isOn => stateOn;
  String get connectionType => 'Wi-Fi';
  
  static String _mapDeviceTypeToCategory(String deviceType) {
    final type = deviceType.toLowerCase();
    if (type.contains('camera')) return 'Cameras';
    if (type.contains('light') || type.contains('lamp')) return 'Lightning';
    return 'Electrical';
  }

  SimpleDeviceModel({
    required this.id,
    required this.name,
    this.deviceType = 'light',
    this.roomName,
    this.stateOn = false,
    this.ipAddress,
    this.lastSeenAt,
    this.updatedAt,
  });

  factory SimpleDeviceModel.fromJson(Map<String, dynamic> json) {
    return SimpleDeviceModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Device',
      deviceType: json['device_type'] ?? 'light',
      roomName: json['room_name'],
      stateOn: json['state_on'] ?? false,
      ipAddress: json['ip_address'],
      lastSeenAt: json['last_seen_at'] != null
          ? DateTime.tryParse(json['last_seen_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }
}

class SimpleDeviceRepository {
  SimpleDeviceRepository._();

  static final SimpleDeviceRepository instance = SimpleDeviceRepository._();

  final ValueNotifier<List<SimpleDeviceModel>> devicesNotifier =
      ValueNotifier<List<SimpleDeviceModel>>([]);
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> errorNotifier = ValueNotifier(null);
  final Set<String> _toggleInFlightIds = <String>{};

  final SimpleDeviceService _service = SimpleDeviceService.instance;

  List<SimpleDeviceModel> _dedupeDevicesByIp(List<SimpleDeviceModel> devices) {
    final seenKeys = <String>{};
    final dedupedDevices = <SimpleDeviceModel>[];

    for (final device in devices) {
      final host = device.ipAddress?.trim();
      final uniqueKey = (host == null || host.isEmpty) ? 'id:${device.id}' : 'ip:$host';
      if (seenKeys.add(uniqueKey)) {
        dedupedDevices.add(device);
      }
    }

    return dedupedDevices;
  }

  Future<void> loadDevices() async {
    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final result = await _service.getAllDevices();
      if (result.isNotEmpty) {
        devicesNotifier.value = _dedupeDevicesByIp(
          result
              .map((d) => SimpleDeviceModel.fromJson(d as Map<String, dynamic>))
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

  Future<bool> toggleDevice(String deviceId) async {
    if (_toggleInFlightIds.contains(deviceId)) {
      return false;
    }

    final device = devicesNotifier.value
        .firstWhere((d) => d.id == deviceId, orElse: () => SimpleDeviceModel(id: '', name: ''));

    if (device.id.isEmpty) return false;

    final host = device.ipAddress?.trim();
    if (host == null || host.isEmpty) {
      return false;
    }

    _toggleInFlightIds.add(deviceId);
    try {
      final nextState = !device.stateOn;
      final reached = await Esp32LightApi.instance.setLightState(
        nextState,
        hostOverride: host,
      );

      if (!reached) {
        return false;
      }

      final result = await _service.toggleDeviceState(deviceId, nextState);

      device.stateOn = nextState;
      if (result != null) {
        device.updatedAt = result['updated_at'] != null
            ? DateTime.tryParse(result['updated_at'])
            : null;
      }
      devicesNotifier.value = [...devicesNotifier.value];
      return true;
    } catch (e) {
      errorNotifier.value = 'Failed to toggle device: $e';
      print('Error toggling device: $e');
      return false;
    } finally {
      _toggleInFlightIds.remove(deviceId);
    }
  }

  void clearError() {
    errorNotifier.value = null;
  }
}
