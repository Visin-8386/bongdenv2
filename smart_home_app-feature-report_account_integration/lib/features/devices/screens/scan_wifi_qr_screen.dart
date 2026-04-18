import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smart_home_app/features/devices/models/wifi_qr_payload.dart';

class ScanWifiQrScreen extends StatefulWidget {
  const ScanWifiQrScreen({super.key});

  @override
  State<ScanWifiQrScreen> createState() => _ScanWifiQrScreenState();
}

class _ScanWifiQrScreenState extends State<ScanWifiQrScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scanLineAnimation;
  final MobileScannerController _scannerController = MobileScannerController();
  bool _scanLocked = false;
  bool _invalidPayloadShown = false;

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

  Future<void> _handleScan(String rawValue) async {
    if (_scanLocked) {
      return;
    }

    WifiQrPayload payload;
    try {
      payload = WifiQrPayload.fromQrRaw(rawValue);
    } on FormatException {
      if (!_invalidPayloadShown && mounted) {
        _invalidPayloadShown = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR is not a valid Wi-Fi payload.')),
        );
        Future.delayed(const Duration(seconds: 2), () {
          _invalidPayloadShown = false;
        });
      }
      return;
    }

    _scanLocked = true;
    await _scannerController.stop();

    if (!mounted) {
      return;
    }

    Navigator.pop(context, payload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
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
                  _handleScan(raw.trim());
                }
              },
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white, size: 28),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'Scan Wi-Fi QR',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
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
                const Spacer(),
                const Text(
                  'Scan a standard Wi-Fi QR like WIFI:S:MyWifi;T:WPA;P:password;;',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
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
          bottomLeft: !isTop && isLeft ? const Radius.circular(24) : Radius.zero,
          bottomRight: !isTop && !isLeft ? const Radius.circular(24) : Radius.zero,
        ),
      ),
    );
  }
}