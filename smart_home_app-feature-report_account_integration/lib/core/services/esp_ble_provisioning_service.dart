import 'package:flutter_esp_ble_prov/flutter_esp_ble_prov.dart';

class EspBleProvisioningService {
  EspBleProvisioningService._();

  static final EspBleProvisioningService instance = EspBleProvisioningService._();

  final FlutterEspBleProv _plugin = FlutterEspBleProv();

  Future<List<String>> scanBleDevices({required String prefix}) async {
    return _plugin.scanBleDevices(prefix);
  }

  Future<List<String>> scanWifiNetworks({
    required String deviceName,
    required String proofOfPossession,
  }) async {
    return _plugin.scanWifiNetworks(deviceName, proofOfPossession);
  }

  Future<bool> provisionWifi({
    required String deviceName,
    required String proofOfPossession,
    required String ssid,
    required String passphrase,
  }) async {
    final result = await _plugin.provisionWifi(
      deviceName,
      proofOfPossession,
      ssid,
      passphrase,
    );
    return result == true;
  }
}
