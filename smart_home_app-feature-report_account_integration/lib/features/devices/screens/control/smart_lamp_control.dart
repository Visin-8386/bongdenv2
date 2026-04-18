import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/features/devices/widgets/arc_slider.dart';

class SmartLampControl extends StatefulWidget {
  final DeviceModel device;
  const SmartLampControl({super.key, required this.device});

  @override
  State<SmartLampControl> createState() => _SmartLampControlState();
}

class _SmartLampControlState extends State<SmartLampControl> {
  int _selectedTab = 0; // 0: White, 1: Color, 2: Scene
  double _brightness = 0.85;
  double _colorVal = 0.64;
  static const double _defaultArcSize = 240;
  bool _scheduleEnabled = false;
  TimeOfDay? _scheduleOnTime;
  TimeOfDay? _scheduleOffTime;
  Timer? _scheduleTimer;
  String? _lastOnExecutionKey;
  String? _lastOffExecutionKey;

  @override
  void initState() {
    super.initState();
    _scheduleTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      _runScheduleTick();
    });
  }

  @override
  void dispose() {
    _scheduleTimer?.cancel();
    super.dispose();
  }

  String _timeLabel(TimeOfDay? time) {
    if (time == null) {
      return '--:--';
    }
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _runScheduleTick() async {
    if (!_scheduleEnabled) {
      return;
    }

    final now = DateTime.now();
    final minuteKey =
        '${now.year}-${now.month}-${now.day}-${now.hour}-${now.minute}';

    if (_scheduleOnTime != null &&
        now.hour == _scheduleOnTime!.hour &&
        now.minute == _scheduleOnTime!.minute &&
        _lastOnExecutionKey != minuteKey) {
      _lastOnExecutionKey = minuteKey;
      await DeviceRepository.instance.setDeviceState(widget.device.id, true);
    }

    if (_scheduleOffTime != null &&
        now.hour == _scheduleOffTime!.hour &&
        now.minute == _scheduleOffTime!.minute &&
        _lastOffExecutionKey != minuteKey) {
      _lastOffExecutionKey = minuteKey;
      await DeviceRepository.instance.setDeviceState(widget.device.id, false);
    }
  }

  Future<void> _pickOnTime(StateSetter setModalState) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _scheduleOnTime ?? TimeOfDay.now(),
    );
    if (selected == null) {
      return;
    }
    setModalState(() {
      _scheduleOnTime = selected;
    });
    setState(() {
      _scheduleOnTime = selected;
    });
  }

  Future<void> _pickOffTime(StateSetter setModalState) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _scheduleOffTime ?? TimeOfDay.now(),
    );
    if (selected == null) {
      return;
    }
    setModalState(() {
      _scheduleOffTime = selected;
    });
    setState(() {
      _scheduleOffTime = selected;
    });
  }

  Future<void> _showScheduleSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                20 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Auto ON/OFF schedule',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Switch(
                        value: _scheduleEnabled,
                        onChanged: (value) {
                          setModalState(() {
                            _scheduleEnabled = value;
                          });
                          setState(() {
                            _scheduleEnabled = value;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.power_settings_new_rounded,
                      color: Color(0xFF4159E6),
                    ),
                    title: const Text('Turn ON at'),
                    subtitle: Text(_timeLabel(_scheduleOnTime)),
                    trailing: TextButton(
                      onPressed: () => _pickOnTime(setModalState),
                      child: const Text('Select'),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.power_off_rounded,
                      color: Color(0xFF4159E6),
                    ),
                    title: const Text('Turn OFF at'),
                    subtitle: Text(_timeLabel(_scheduleOffTime)),
                    trailing: TextButton(
                      onPressed: () => _pickOffTime(setModalState),
                      child: const Text('Select'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4159E6),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 430;
        final arcSize = compact ? 200.0 : _defaultArcSize;

        return Column(
          children: [
            _buildTabs(),
            SizedBox(height: compact ? 12 : 24),
            Expanded(
              child: _selectedTab == 0
                  ? _buildWhiteMode(arcSize: arcSize, compact: compact)
                  : _buildColorMode(arcSize: arcSize, compact: compact),
            ),
            SizedBox(height: compact ? 8 : 12),
            _buildScheduleButton(),
            SizedBox(height: compact ? 12 : 20),
          ],
        );
      },
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildTabItem('White', 0),
          _buildTabItem('Color', 1),
          _buildTabItem('Scene', 2),
        ],
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    bool selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF4159E6) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : const Color(0xFF6B7280),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWhiteMode({required double arcSize, required bool compact}) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: ArcSlider(
              value: _brightness,
              onChanged: (val) => setState(() => _brightness = val),
              thumbColor: Colors.white,
              colors: const [Color(0xFFFDE68A), Color(0xFFD3DCFE)],
              size: arcSize,
              child: Image.asset(
                'lib/shared/image/den.png',
                width: 90,
                height: 90,
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 2 : 8),
        _buildSlider(
          Icons.wb_sunny_outlined,
          _brightness,
          (val) => setState(() => _brightness = val),
          '${(_brightness * 100).toInt()}%',
        ),
      ],
    );
  }

  Widget _buildColorMode({required double arcSize, required bool compact}) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: ArcSlider(
              value: _colorVal,
              onChanged: (val) => setState(() => _colorVal = val),
              thumbColor: const Color(0xFF4159E6),
              colors: const [
                Color(0xFFFF0000),
                Color(0xFFFFFF00),
                Color(0xFF00FF00),
                Color(0xFF00FFFF),
                Color(0xFF0000FF),
                Color(0xFFFF00FF),
                Color(0xFFFF0000),
              ],
              fullTrackColor: true,
              size: arcSize,
              child: Image.asset(
                'lib/shared/image/den.png',
                width: 90,
                height: 90,
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 2 : 8),
        _buildSlider(
          Icons.wb_sunny_outlined,
          _brightness,
          (val) => setState(() => _brightness = val),
          '${(_brightness * 100).toInt()}%',
        ),
        SizedBox(height: compact ? 8 : 16),
        _buildSlider(
          Icons.tonality_outlined,
          _colorVal,
          (val) => setState(() => _colorVal = val),
          '${(_colorVal * 100).toInt()}%',
        ),
      ],
    );
  }

  Widget _buildSlider(
    IconData icon,
    double value,
    ValueChanged<double> onChanged,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF6B7280), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF4159E6),
                inactiveTrackColor: const Color(0xFFE5E7EB),
                thumbColor: Colors.white,
                trackHeight: 8,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
              ),
              child: Slider(value: value, onChanged: onChanged),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 44,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF191919),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleButton() {
    final scheduleText = _scheduleEnabled
        ? 'Schedule ON ${_timeLabel(_scheduleOnTime)} / OFF ${_timeLabel(_scheduleOffTime)}'
        : 'Schedule Automatic ON/OFF';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: _showScheduleSheet,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF0F2FF),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child: Text(
            scheduleText,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4159E6),
            ),
          ),
        ),
      ),
    );
  }
}
