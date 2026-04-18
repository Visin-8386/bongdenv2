import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/core/services/esp32_light_api.dart';
import 'package:smart_home_app/features/devices/screens/control/ac_control.dart';
import 'package:smart_home_app/features/devices/screens/control/camera_control.dart';
import 'package:smart_home_app/features/devices/screens/control/smart_lamp_control.dart';
import 'package:smart_home_app/features/devices/screens/control/speaker_control.dart';
import 'package:smart_home_app/features/devices/screens/enter_setup_code_screen.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class ControlDeviceScreen extends StatefulWidget {
  final String deviceId;

  const ControlDeviceScreen({super.key, required this.deviceId});

  @override
  State<ControlDeviceScreen> createState() => _ControlDeviceScreenState();
}

class _ControlDeviceScreenState extends State<ControlDeviceScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  Timer? _espStateSyncTimer;
  Timer? _insightsSyncTimer;
  Timer? _scheduledVoiceTimer;
  bool _speechReady = false;
  bool _isListening = false;
  bool _isExecutingVoiceCommand = false;
  bool _isStartingWifiChange = false;
  String _recognizedText = '';
  String _voiceStatus =
      'Tap mic and say things like "tôi ngủ đây" or "bật đèn 30 phút".';
  String? _scheduledActionLabel;
  List<Map<String, dynamic>> _recentHistory = const [];
  List<String> _anomalyAlerts = const [];

  Future<void> _confirmDeleteDevice(DeviceModel device) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete device?'),
          content: Text(
            'Remove "${device.name}" from your devices list? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    final success = await DeviceRepository.instance.deleteDevice(device.id);
    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Device deleted successfully.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot delete device right now. Please try again.'),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _startEspStateSync();
    _startInsightsSync();
  }

  @override
  void dispose() {
    _espStateSyncTimer?.cancel();
    _insightsSyncTimer?.cancel();
    _scheduledVoiceTimer?.cancel();
    _speech.stop();
    super.dispose();
  }

  void _startEspStateSync() {
    DeviceRepository.instance.syncDevicePowerFromEsp(widget.deviceId);
    _espStateSyncTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      DeviceRepository.instance.syncDevicePowerFromEsp(widget.deviceId);
    });
  }

  void _startInsightsSync() {
    _refreshInsights();
    _insightsSyncTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _refreshInsights();
    });
  }

  Future<void> _refreshInsights() async {
    try {
      final history = await DeviceRepository.instance.getDeviceHistory(
        widget.deviceId,
      );
      final anomalies = await DeviceRepository.instance.getDeviceAnomalies(
        widget.deviceId,
      );

      if (!mounted) {
        return;
      }

      final anomalyList = <String>[];
      if (anomalies != null && anomalies['alerts'] is List) {
        for (final alert in anomalies['alerts'] as List<dynamic>) {
          if (alert is Map<String, dynamic> && alert['message'] is String) {
            anomalyList.add(alert['message'] as String);
          }
        }
      }

      setState(() {
        _recentHistory = history
            .take(6)
            .whereType<Map<String, dynamic>>()
            .toList();
        _anomalyAlerts = anomalyList;
      });
    } catch (_) {
      // Keep UI usable even if insights endpoint is temporarily unavailable.
    }
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (!mounted) {
          return;
        }
        if (status == 'done' || status == 'notListening') {
          setState(() {
            _isListening = false;
          });
        }
      },
      onError: (error) {
        if (!mounted) {
          return;
        }
        setState(() {
          _voiceStatus = 'Speech error: ${error.errorMsg}';
          _isListening = false;
        });
      },
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _speechReady = available;
      _voiceStatus = available
          ? 'Voice control is ready.'
          : 'Speech recognition is not available on this device.';
    });
  }

  Future<void> _toggleVoiceListening(DeviceModel device) async {
    if (!_speechReady) {
      setState(() {
        _voiceStatus = 'Speech recognition is not available.';
      });
      return;
    }

    if (_isExecutingVoiceCommand) {
      return;
    }

    if (_isListening) {
      await _speech.stop();
      if (!mounted) {
        return;
      }
      setState(() {
        _isListening = false;
        _voiceStatus = 'Voice listening stopped.';
      });
      return;
    }

    setState(() {
      _recognizedText = '';
      _voiceStatus = 'Listening... say "bật" or "tắt".';
      _isListening = true;
    });

    await _speech.listen(
      localeId: 'vi_VN',
      listenMode: stt.ListenMode.confirmation,
      partialResults: true,
      onResult: (result) {
        if (!mounted) {
          return;
        }

        setState(() {
          _recognizedText = result.recognizedWords;
        });

        if (result.finalResult) {
          _executeVoiceCommand(result.recognizedWords, device);
        }
      },
    );
  }

  String _normalizeText(String text) {
    return text.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _containsOnCommand(String text) {
    return text.contains('bật') ||
        text.contains('mo ') ||
        text.contains('mở') ||
        text.contains('on') ||
        text.contains('turn on') ||
        text.contains('switch on');
  }

  bool _containsOffCommand(String text) {
    return text.contains('tắt') ||
        text.contains('tat') ||
        text.contains('off') ||
        text.contains('turn off') ||
        text.contains('switch off');
  }

  bool _containsSleepIntent(String text) {
    return text.contains('ngủ') ||
        text.contains('di ngu') ||
        text.contains('đi ngủ') ||
        text.contains('toi ngu day') ||
        text.contains('tôi ngủ đây');
  }

  bool _containsAwayIntent(String text) {
    return text.contains('ra ngoài') ||
        text.contains('ra ngoai') ||
        text.contains('đi ra ngoài') ||
        text.contains('toi ra ngoai') ||
        text.contains('tôi ra ngoài');
  }

  int? _extractMinutes(String text) {
    final match = RegExp(r'(\d+)\s*(phút|phut|minute|min)').firstMatch(text);
    if (match == null) {
      return null;
    }
    final value = int.tryParse(match.group(1) ?? '');
    if (value == null || value <= 0) {
      return null;
    }
    return value;
  }

  Future<bool> _applyStateWithReason(
    DeviceModel device,
    bool state,
    String source,
    String note,
  ) async {
    final success = await DeviceRepository.instance.setDeviceState(
      device.id,
      state,
      source: source,
      note: note,
    );
    await _refreshInsights();
    return success;
  }

  Future<void> _startWifiChange(DeviceModel device) async {
    final host = device.ipAddress?.trim();
    if (host == null || host.isEmpty) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Device IP is missing. Wait for the device to report back first.',
          ),
        ),
      );
      return;
    }

    if (_isStartingWifiChange) {
      return;
    }

    setState(() {
      _isStartingWifiChange = true;
    });

    final accepted = await Esp32LightApi.instance.requestProvisioningMode(
      hostOverride: host,
    );
    if (!mounted) {
      return;
    }

    setState(() {
      _isStartingWifiChange = false;
    });

    if (!accepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot switch device into Wi-Fi change mode. Check the connection and try again.',
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Device is ready for Wi-Fi change. Enter setup code to send new Wi-Fi.',
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EnterSetupCodeScreen(
          initialServiceName: 'PROV_LIGHT',
          deviceName: device.name,
          deviceImage: device.imagePath,
          deviceCategory: device.category,
          deviceRoom: device.room ?? 'Living Room',
          existingDeviceId: device.id,
        ),
      ),
    );
  }

  void _scheduleStateChange({
    required DeviceModel device,
    required bool targetState,
    required int minutes,
    required String note,
  }) {
    _scheduledVoiceTimer?.cancel();
    _scheduledVoiceTimer = Timer(Duration(minutes: minutes), () async {
      await _applyStateWithReason(
        device,
        targetState,
        'voice_schedule',
        '$note (executed after ${minutes}m)',
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _scheduledActionLabel = null;
        _voiceStatus = targetState
            ? 'Scheduled action executed: device turned ON.'
            : 'Scheduled action executed: device turned OFF.';
      });
    });

    setState(() {
      _scheduledActionLabel = targetState
          ? 'Scheduled: turn ON in $minutes minutes'
          : 'Scheduled: turn OFF in $minutes minutes';
    });
  }

  Future<void> _executeVoiceCommand(String words, DeviceModel device) async {
    if (_isExecutingVoiceCommand) {
      return;
    }

    final normalized = _normalizeText(words);
    final minutes = _extractMinutes(normalized);

    if (_containsSleepIntent(normalized)) {
      setState(() {
        _isExecutingVoiceCommand = true;
        _voiceStatus = 'Sleep intent detected. Turning device off...';
      });

      final success = await _applyStateWithReason(
        device,
        false,
        'voice_context',
        'Context command: sleep mode',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isExecutingVoiceCommand = false;
        _isListening = false;
        _voiceStatus = success
            ? 'Done. Device turned OFF for sleep mode.'
            : 'Cannot reach device. Check ESP32 IP/Wi-Fi.';
      });
      await _speech.stop();
      return;
    }

    if (_containsAwayIntent(normalized)) {
      setState(() {
        _isExecutingVoiceCommand = true;
        _voiceStatus = 'Away intent detected. Turning device off...';
      });

      final success = await _applyStateWithReason(
        device,
        false,
        'voice_context',
        'Context command: away mode',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isExecutingVoiceCommand = false;
        _isListening = false;
        _voiceStatus = success
            ? 'Done. Device turned OFF for away mode.'
            : 'Cannot reach device. Check ESP32 IP/Wi-Fi.';
      });
      await _speech.stop();
      return;
    }

    bool? targetState;
    if (_containsOnCommand(normalized)) {
      targetState = true;
    } else if (_containsOffCommand(normalized)) {
      targetState = false;
    }

    if (targetState == null) {
      if (!mounted) {
        return;
      }
      setState(() {
        _voiceStatus = 'I heard "$words" but could not detect on/off.';
        _isListening = false;
      });
      await _speech.stop();
      return;
    }

    setState(() {
      _isExecutingVoiceCommand = true;
      _voiceStatus = targetState!
          ? 'Turning device on...'
          : 'Turning device off...';
    });

    bool success;
    if (minutes != null && targetState) {
      success = await _applyStateWithReason(
        device,
        true,
        'voice_context',
        'Voice command: ON for $minutes minutes',
      );
      if (success) {
        _scheduleStateChange(
          device: device,
          targetState: false,
          minutes: minutes,
          note: 'Auto OFF after ON-duration voice command',
        );
      }
    } else if (minutes != null && !targetState) {
      success = true;
      _scheduleStateChange(
        device: device,
        targetState: false,
        minutes: minutes,
        note: 'Voice command requested delayed OFF',
      );
      _voiceStatus = 'Scheduled OFF in $minutes minutes.';
    } else {
      success = await _applyStateWithReason(
        device,
        targetState,
        'voice',
        'Voice command: ${targetState ? 'turn on' : 'turn off'}',
      );
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isExecutingVoiceCommand = false;
      _isListening = false;
      _voiceStatus = success
          ? 'Voice command applied: ${targetState! ? 'ON' : 'OFF'}.'
          : 'Cannot reach device. Check ESP32 IP/Wi-Fi.';
    });

    await _speech.stop();

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot reach device. Check ESP32 IP/Wi-Fi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<DeviceModel>>(
      valueListenable: DeviceRepository.instance.devicesNotifier,
      builder: (context, devices, _) {
        final device = devices.firstWhere(
          (d) => d.id == widget.deviceId,
          orElse: () => DeviceModel(
            id: '',
            name: 'Unknown',
            imagePath: '',
            category: 'Unknown',
            room: '',
            connectionType: '',
          ),
        );

        if (device.id.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Device not found')),
          );
        }

        Widget controlBody;
        final nameLower = device.name.toLowerCase();

        if (device.category == 'Lightning' || nameLower.contains('lamp')) {
          controlBody = SmartLampControl(device: device);
        } else if (device.category == 'Cameras' ||
            nameLower.contains('cctv') ||
            nameLower.contains('webcam')) {
          controlBody = CameraControl(device: device);
        } else if (nameLower.contains('speaker')) {
          controlBody = SpeakerControl(device: device);
        } else if (nameLower.contains('conditioner')) {
          controlBody = ACControl(device: device);
        } else {
          controlBody = const Center(
            child: Text('Control interface not available for this device.'),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF9F9FB),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Control Device',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF191919),
              ),
            ),
            centerTitle: true,
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: Color(0xFF191919),
                ),
                onSelected: (value) {
                  if (value == 'delete') {
                    _confirmDeleteDevice(device);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Delete device'),
                  ),
                ],
              ),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final controlPanelHeight = constraints.maxHeight < 720
                  ? 430.0
                  : constraints.maxHeight * 0.58;

              return Scrollbar(
                thumbVisibility: true,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      children: [
                        _buildDeviceHeader(context, device),
                        _buildVoiceControlPanel(context, device),
                        _buildWifiChangePanel(context, device),
                        _buildInsightsPanel(),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: controlPanelHeight,
                          child: controlBody,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDeviceHeader(BuildContext context, DeviceModel device) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        children: [
          Image.asset(
            device.imagePath.contains('image.png')
                ? 'figma/50_Light_control device - smart v1 cctv.png'
                : device.imagePath,
            width: 44,
            height: 44,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF191919),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  device.room ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: device.isOn,
            onChanged: (val) async {
              final success = await DeviceRepository.instance.setDeviceState(
                device.id,
                val,
                source: 'app_manual',
                note: 'Manual toggle from control screen',
              );
              await _refreshInsights();
              if (!success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cannot reach device. Check ESP32 IP/Wi-Fi.'),
                  ),
                );
              }
            },
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF4159E6),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFE5E7EB),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceControlPanel(BuildContext context, DeviceModel device) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F4FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.mic_none_rounded,
                    color: Color(0xFF4159E6),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Voice control',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF191919),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _toggleVoiceListening(device),
                  style: TextButton.styleFrom(
                    backgroundColor: _isListening
                        ? const Color(0xFFEEF2FF)
                        : const Color(0xFF4159E6),
                    foregroundColor: _isListening
                        ? const Color(0xFF4159E6)
                        : Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    size: 18,
                  ),
                  label: Text(_isListening ? 'Stop' : 'Speak'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _voiceStatus,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.4,
              ),
            ),
            if (_recognizedText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Heard: $_recognizedText',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF191919),
                ),
              ),
            ],
            if (_scheduledActionLabel != null) ...[
              const SizedBox(height: 8),
              Text(
                _scheduledActionLabel!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4159E6),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWifiChangePanel(BuildContext context, DeviceModel device) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.wifi_rounded, color: Color(0xFF4159E6)),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Change Wi-Fi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF191919),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Put the device back into BLE setup mode without losing the saved credentials.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: _isStartingWifiChange
                  ? null
                  : () => _startWifiChange(device),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEEF2FF),
                foregroundColor: const Color(0xFF4159E6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(_isStartingWifiChange ? 'Starting...' : 'Change'),
            ),
          ],
        ),
      ),
    );
  }

  String _buildInsightsSummaryText() {
    if (_anomalyAlerts.isEmpty && _recentHistory.isEmpty) {
      return 'No recent activity yet.';
    }

    final anomalies = _anomalyAlerts.length;
    final activities = _recentHistory.length;
    final parts = <String>[];

    if (anomalies > 0) {
      parts.add('$anomalies alert${anomalies == 1 ? '' : 's'}');
    }
    if (activities > 0) {
      parts.add('$activities recent event${activities == 1 ? '' : 's'}');
    }

    return parts.join(' • ');
  }

  Future<void> _showInsightsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Activity insights',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF191919),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_anomalyAlerts.isNotEmpty) ...[
                          const Text(
                            'Alerts',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF191919),
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final message in _anomalyAlerts)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF4E5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                message,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF8A5A00),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          const SizedBox(height: 10),
                        ],
                        const Text(
                          'Recent activity',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF191919),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_recentHistory.isEmpty)
                          const Text(
                            'No recent activity yet.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                            ),
                          )
                        else
                          for (final item in _recentHistory)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                '${(item['state_on'] == true) ? 'ON' : 'OFF'} • ${item['source'] ?? 'unknown'} • ${item['note'] ?? 'No details'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF374151),
                                  height: 1.35,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInsightsPanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Activity insights',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF191919),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _buildInsightsSummaryText(),
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _showInsightsSheet,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFEEF2FF),
                  foregroundColor: const Color(0xFF4159E6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text(
                  'View details',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
