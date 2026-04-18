import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:smart_home_app/features/devices/screens/device_connect_screen.dart';

class EnterSetupCodeScreen extends StatefulWidget {
  final String initialServiceName;
  final String deviceName;
  final String deviceImage;
  final String deviceCategory;
  final String deviceRoom;
  final String? existingDeviceId;

  const EnterSetupCodeScreen({
    super.key,
    this.initialServiceName = 'PROV_LIGHT',
    this.deviceName = 'ESP32 Light',
    this.deviceImage = 'lib/shared/image/den.png',
    this.deviceCategory = 'Lightning',
    this.deviceRoom = 'Living Room',
    this.existingDeviceId,
  });

  @override
  State<EnterSetupCodeScreen> createState() => _EnterSetupCodeScreenState();
}

class _EnterSetupCodeScreenState extends State<EnterSetupCodeScreen> {
  late final TextEditingController _serviceNameController;
  final TextEditingController _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _serviceNameController = TextEditingController(
      text: widget.initialServiceName,
    );
  }

  @override
  void dispose() {
    _serviceNameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _onContinue() {
    final serviceName = _serviceNameController.text.trim();
    final setupCode = _codeController.text.trim();
    if (serviceName.isEmpty || setupCode.isEmpty) {
      return;
    }

    final rawPayload = jsonEncode({
      'ver': 'v1',
      'name': serviceName,
      'pop': setupCode,
      'transport': 'ble',
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DeviceConnectScreen(
          deviceName: widget.deviceName,
          deviceImage: widget.deviceImage,
          deviceCategory: widget.deviceCategory,
          deviceRoom: widget.deviceRoom,
          setupCode: setupCode,
          provisioningPayloadRaw: rawPayload,
          existingDeviceId: widget.existingDeviceId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Enter setup code manually',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191919),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Only applies to material devices only. Find the setup code on the device, packaging, or manual',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 48),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _serviceNameController,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  onChanged: (text) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Device service name (e.g. PROV_LIGHT)',
                    hintStyle: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontWeight: FontWeight.w400,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _codeController,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  onChanged: (text) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'e.g. K7CDL6S2MK',
                    hintStyle: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontWeight: FontWeight.w400,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed:
                      _serviceNameController.text.trim().isNotEmpty &&
                          _codeController.text.trim().isNotEmpty
                      ? _onContinue
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4159E6),
                    disabledBackgroundColor: const Color(
                      0xFF4159E6,
                    ).withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
