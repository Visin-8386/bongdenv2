import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/features/devices/models/provisioning_payload.dart';
import 'package:smart_home_app/features/devices/screens/device_connect_screen.dart';
import 'package:smart_home_app/features/devices/screens/enter_setup_code_screen.dart';

class ScanDeviceScreen extends StatefulWidget {
  const ScanDeviceScreen({super.key});

  @override
  State<ScanDeviceScreen> createState() => _ScanDeviceScreenState();
}

class _ScanDeviceScreenState extends State<ScanDeviceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scanLineAnimation;
  bool _isScanning = true;
  final MobileScannerController _scannerController = MobileScannerController();
  bool _invalidPayloadShown = false;

  bool _looksLikeExistingDevice(ProvisioningPayload payload) {
    if (DeviceRepository.instance.devicesNotifier.value.isEmpty) {
      return false;
    }

    final normalizedName = payload.name.toLowerCase();
    return normalizedName == 'prov_light' ||
        normalizedName.contains('prov') ||
        DeviceRepository.instance.devicesNotifier.value.any((device) {
          final deviceName = device.name.toLowerCase();
          return deviceName.contains('esp32') || deviceName.contains('lamp') || deviceName.contains('light');
        });
  }

  Future<bool> _confirmReprovision(ProvisioningPayload payload) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Device already exists'),
          content: Text(
            'This QR looks like a device that is already in your app. Reprovisioning will change the Wi-Fi credentials for "${payload.name}". Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Reprovision'),
            ),
          ],
        );
      },
    );

    return confirmed ?? false;
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanLineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onScanSuccess(String rawValue) async {
    if (!_isScanning) {
      return;
    }

    ProvisioningPayload payload;
    try {
      payload = ProvisioningPayload.fromQrRaw(rawValue);
    } on FormatException {
      if (!_invalidPayloadShown && mounted) {
        _invalidPayloadShown = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR is not a valid ESP provisioning payload.')),
        );
        Future.delayed(const Duration(seconds: 2), () {
          _invalidPayloadShown = false;
        });
      }
      return;
    }

    setState(() {
      _isScanning = false;
    });

    if (_looksLikeExistingDevice(payload)) {
      final confirmed = await _confirmReprovision(payload);
      if (!confirmed) {
        if (mounted) {
          setState(() {
            _isScanning = true;
          });
        }
        return;
      }
    }

    await _scannerController.stop();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DeviceConnectScreen(
            deviceName: payload.name,
            deviceImage: 'lib/shared/image/den.png',
            deviceCategory: 'Lightning',
            provisioningPayloadRaw: payload.raw,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFF1C1C1E,
      ), // Dark bg placeholder for camera
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _scannerController,
              onDetect: (capture) {
                if (capture.barcodes.isEmpty) {
                  return;
                }
                final raw = capture.barcodes.first.rawValue;
                if (raw != null && raw.trim().isNotEmpty) {
                  _onScanSuccess(raw.trim());
                }
              },
            ),
          ),
          // Dark overlay
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),
          SafeArea(
            child: Column(
              children: [
                // AppBar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 28,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'Scan Device',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.more_vert,
                          color: Colors.white,
                          size: 28,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Scan Frame
                GestureDetector(
                  onTap: () {},
                  child: SizedBox(
                    width: 280,
                    height: 280,
                    child: Stack(
                      children: [
                        _buildCorners(),
                        AnimatedBuilder(
                          animation: _scanLineAnimation,
                          builder: (context, child) {
                            return Positioned(
                              top: _scanLineAnimation.value * 276,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.8),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                const Text(
                  "Can't scan the QR code?",
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EnterSetupCodeScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'Enter setup code manually',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 48),

                // Bottom Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildBottomButton(Icons.folder_outlined),
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF3F54DE),
                              width: 3,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      _buildBottomButton(Icons.image_outlined),
                    ],
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(IconData icon) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white),
    );
  }

  Widget _buildCorners() {
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          child: _buildCorner(isTop: true, isLeft: true),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: _buildCorner(isTop: true, isLeft: false),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          child: _buildCorner(isTop: false, isLeft: true),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: _buildCorner(isTop: false, isLeft: false),
        ),
      ],
    );
  }

  Widget _buildCorner({required bool isTop, required bool isLeft}) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        border: Border(
          top: isTop
              ? const BorderSide(color: Colors.white, width: 4)
              : BorderSide.none,
          bottom: !isTop
              ? const BorderSide(color: Colors.white, width: 4)
              : BorderSide.none,
          left: isLeft
              ? const BorderSide(color: Colors.white, width: 4)
              : BorderSide.none,
          right: !isLeft
              ? const BorderSide(color: Colors.white, width: 4)
              : BorderSide.none,
        ),
        borderRadius: BorderRadius.only(
          topLeft: isTop && isLeft ? const Radius.circular(24) : Radius.zero,
          topRight: isTop && !isLeft ? const Radius.circular(24) : Radius.zero,
          bottomLeft: !isTop && isLeft
              ? const Radius.circular(24)
              : Radius.zero,
          bottomRight: !isTop && !isLeft
              ? const Radius.circular(24)
              : Radius.zero,
        ),
      ),
    );
  }
}
