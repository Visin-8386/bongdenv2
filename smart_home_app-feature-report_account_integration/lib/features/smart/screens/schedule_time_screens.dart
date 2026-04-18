import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../home/screens/home_screen.dart';
import 'smart_screens.dart';

class ScheduleTimeHourScreen extends StatefulWidget {
  const ScheduleTimeHourScreen({super.key});

  @override
  State<ScheduleTimeHourScreen> createState() => _ScheduleTimeHourScreenState();
}

class _ScheduleTimeHourScreenState extends State<ScheduleTimeHourScreen> {
  int _selectedHour = 21;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Schedule Time',
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const _RepeatRow(),
                      const SizedBox(height: 16),
                      const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
                      const SizedBox(height: 24),
                      _TimeValueBox(
                        hour: _selectedHour,
                        minute: 0,
                        activePart: _ActivePart.hour,
                      ),
                      const SizedBox(height: 26),
                      _HourDial(
                        selectedHour: _selectedHour,
                        onSelected: (hour) => setState(() => _selectedHour = hour),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _BottomPrimaryButton(
            title: 'Continue',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ScheduleTimeMinuteScreen(selectedHour: _selectedHour),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ScheduleTimeMinuteScreen extends StatefulWidget {
  const ScheduleTimeMinuteScreen({super.key, required this.selectedHour});

  final int selectedHour;

  @override
  State<ScheduleTimeMinuteScreen> createState() => _ScheduleTimeMinuteScreenState();
}

class _ScheduleTimeMinuteScreenState extends State<ScheduleTimeMinuteScreen> {
  int _selectedMinute = 45;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Schedule Time',
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const _RepeatRow(),
                      const SizedBox(height: 16),
                      const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
                      const SizedBox(height: 24),
                      _TimeValueBox(
                        hour: widget.selectedHour,
                        minute: _selectedMinute,
                        activePart: _ActivePart.minute,
                      ),
                      const SizedBox(height: 26),
                      _MinuteDial(
                        selectedMinute: _selectedMinute,
                        onSelected: (minute) => setState(() => _selectedMinute = minute),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _BottomPrimaryButton(
            title: 'Continue',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreateSceneScheduleDetailsScreen(
                    selectedHour: widget.selectedHour,
                    selectedMinute: _selectedMinute,
                    showAddTaskSheetOnOpen: true,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class CreateSceneScheduleDetailsScreen extends StatefulWidget {
  const CreateSceneScheduleDetailsScreen({
    super.key,
    required this.selectedHour,
    required this.selectedMinute,
    this.showAddTaskSheetOnOpen = false,
  });

  final int selectedHour;
  final int selectedMinute;
  final bool showAddTaskSheetOnOpen;

  @override
  State<CreateSceneScheduleDetailsScreen> createState() => _CreateSceneScheduleDetailsScreenState();
}

class _CreateSceneScheduleDetailsScreenState extends State<CreateSceneScheduleDetailsScreen> {
  _SelectedScheduleTask? _selectedTask;

  void _saveSceneAndGoSmart(String sceneName) {
    final title = sceneName.trim().isEmpty ? 'Bedtime Bliss Automation' : sceneName.trim();
    final actionIcon = _selectedTask?.icon ?? Icons.wb_sunny_rounded;
    final actionColor = _selectedTask?.iconColor ?? const Color(0xFFFF9500);

    SmartScreen.addAutomation({
      'title': title,
      'tasks': '1 task',
      'isActive': true,
      'type': 'automation',
      'icons': [
        {'icon': Icons.access_time_filled_rounded, 'color': const Color(0xFF34C759)},
        {'isArrow': true},
        {'icon': actionIcon, 'color': actionColor},
      ],
    });

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen(initialBottomNav: 1)),
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.showAddTaskSheetOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _openAddTaskSheet();
        }
      });
    }
  }

  void _openAddTaskSheet() {
    showModalBottomSheet<_SelectedScheduleTask>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => const _ScheduleAddTaskBottomSheet(),
    ).then((task) {
      if (task != null && mounted) {
        setState(() => _selectedTask = task);
      }
    });
  }

  void _showSceneNameSheet() {
    final controller = TextEditingController(text: 'Bedtime Bliss Automation');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final bottom = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4E4E7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Scene Name',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF191919),
                    height: 1,
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
                const SizedBox(height: 20),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF5F5F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  ),
                  style: const TextStyle(
                    fontSize: 17,
                    color: Color(0xFF191919),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 58,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEBEDF8),
                            foregroundColor: const Color(0xFF3F5CFF),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(29),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 58,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _saveSceneAndGoSmart(controller.text);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3F5CFF),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(29),
                            ),
                          ),
                          child: const Text(
                            'Save',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String get _timeLabel {
    final hh = widget.selectedHour.toString().padLeft(2, '0');
    final mm = widget.selectedMinute.toString().padLeft(2, '0');
    return 'Schedule Time: $hh:$mm PM';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Create Scene',
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF191919)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                _ScheduleConditionCard(timeLabel: _timeLabel),
                const SizedBox(height: 24),
                _ScheduleTaskCard(
                  onOpenAddTask: _openAddTaskSheet,
                  selectedTask: _selectedTask,
                ),
              ],
            ),
          ),
          _BottomPrimaryButton(
            title: 'Save',
            onPressed: _showSceneNameSheet,
            color: const Color(0xFF3A51C6),
          ),
        ],
      ),
    );
  }
}

enum _ActivePart { hour, minute }

class _RepeatRow extends StatelessWidget {
  const _RepeatRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Icon(Icons.sync, color: Color(0xFF191919), size: 20),
        SizedBox(width: 12),
        Text(
          'Repeat',
          style: TextStyle(fontSize: 17, color: Color(0xFF191919), fontWeight: FontWeight.w500, height: 1),
        ),
        Spacer(),
        Text(
          'Every Day',
          style: TextStyle(fontSize: 17, color: Color(0xFF191919), fontWeight: FontWeight.w500, height: 1),
        ),
        SizedBox(width: 8),
        Icon(Icons.chevron_right, color: Color(0xFF191919), size: 24),
      ],
    );
  }
}

class _TimeValueBox extends StatelessWidget {
  const _TimeValueBox({
    required this.hour,
    required this.minute,
    required this.activePart,
  });

  final int hour;
  final int minute;
  final _ActivePart activePart;

  @override
  Widget build(BuildContext context) {
    final hourText = hour.toString().padLeft(2, '0');
    final minuteText = minute.toString().padLeft(2, '0');

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F6),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 46,
            letterSpacing: -0.6,
            fontWeight: FontWeight.w500,
            fontFamily: 'SF Pro Display',
          ),
          children: [
            TextSpan(
              text: hourText,
              style: TextStyle(color: activePart == _ActivePart.hour ? const Color(0xFF191919) : const Color(0xFFB8B8BE)),
            ),
            const TextSpan(text: ' : ', style: TextStyle(color: Color(0xFF191919))),
            TextSpan(
              text: minuteText,
              style: TextStyle(color: activePart == _ActivePart.minute ? const Color(0xFF191919) : const Color(0xFFB8B8BE)),
            ),
          ],
        ),
      ),
    );
  }
}

class _HourDial extends StatelessWidget {
  const _HourDial({required this.selectedHour, required this.onSelected});

  final int selectedHour;
  final ValueChanged<int> onSelected;

  static const _outer = [12, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
  static const _inner = [0, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23];

  @override
  Widget build(BuildContext context) {
    const size = 340.0;
    const outerRadius = 145.0;
    const innerRadius = 88.0;

    final (angle, radius) = _positionForHour(selectedHour);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFDCDDE2)),
            ),
          ),
          CustomPaint(
            size: const Size(size, size),
            painter: _DialLinePainter(
              angle: angle,
              radius: radius,
              dotColor: const Color(0xFF3F5CFF),
            ),
          ),
          ..._buildRing(
            values: _outer,
            radius: outerRadius,
            isSelected: (v) => selectedHour == v,
            onTap: onSelected,
            format: (v) => '$v',
          ),
          ..._buildRing(
            values: _inner,
            radius: innerRadius,
            isSelected: (v) => selectedHour == v,
            onTap: onSelected,
            format: (v) => v == 0 ? '00' : '$v',
          ),
        ],
      ),
    );
  }

  (double, double) _positionForHour(int value) {
    if (_outer.contains(value)) {
      final index = _outer.indexOf(value);
      return _angleForIndex(index, _outer.length, 145.0);
    }
    final index = _inner.indexOf(value);
    return _angleForIndex(index, _inner.length, 88.0);
  }

  (double, double) _angleForIndex(int index, int total, double radius) {
    final angle = -math.pi / 2 + (2 * math.pi * (index / total));
    return (angle, radius);
  }

  List<Widget> _buildRing({
    required List<int> values,
    required double radius,
    required bool Function(int) isSelected,
    required ValueChanged<int> onTap,
    required String Function(int) format,
  }) {
    const center = 170.0;
    return List<Widget>.generate(values.length, (index) {
      final value = values[index];
      final angle = -math.pi / 2 + (2 * math.pi * (index / values.length));
      final dx = center + radius * math.cos(angle);
      final dy = center + radius * math.sin(angle);
      final selected = isSelected(value);

      return Positioned(
        left: dx - 22,
        top: dy - 22,
        child: GestureDetector(
          onTap: () => onTap(value),
          child: Container(
            width: 44,
            height: 44,
            decoration: selected
                ? const BoxDecoration(
                    color: Color(0xFF3F5CFF),
                    shape: BoxShape.circle,
                  )
                : null,
            alignment: Alignment.center,
            child: Text(
              format(value),
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF191919),
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _MinuteDial extends StatelessWidget {
  const _MinuteDial({required this.selectedMinute, required this.onSelected});

  final int selectedMinute;
  final ValueChanged<int> onSelected;

  static const _minutes = [0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55];

  @override
  Widget build(BuildContext context) {
    const size = 340.0;
    const radius = 142.0;

    final index = _minutes.indexOf(selectedMinute);
    final angle = -math.pi / 2 + (2 * math.pi * (index / _minutes.length));

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFDCDDE2)),
            ),
          ),
          CustomPaint(
            size: const Size(size, size),
            painter: _DialLinePainter(
              angle: angle,
              radius: radius,
              dotColor: const Color(0xFF3F5CFF),
            ),
          ),
          ...List<Widget>.generate(_minutes.length, (i) {
            final minute = _minutes[i];
            final mAngle = -math.pi / 2 + (2 * math.pi * (i / _minutes.length));
            final dx = 170 + radius * math.cos(mAngle);
            final dy = 170 + radius * math.sin(mAngle);
            final selected = minute == selectedMinute;

            return Positioned(
              left: dx - 22,
              top: dy - 22,
              child: GestureDetector(
                onTap: () => onSelected(minute),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: selected
                      ? const BoxDecoration(
                          color: Color(0xFF3F5CFF),
                          shape: BoxShape.circle,
                        )
                      : null,
                  alignment: Alignment.center,
                  child: Text(
                    minute.toString().padLeft(2, '0'),
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF191919),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _DialLinePainter extends CustomPainter {
  _DialLinePainter({
    required this.angle,
    required this.radius,
    required this.dotColor,
  });

  final double angle;
  final double radius;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final end = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );

    final linePaint = Paint()
      ..color = dotColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final centerDotPaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;

    canvas.drawLine(center, end, linePaint);
    canvas.drawCircle(center, 5, centerDotPaint);
  }

  @override
  bool shouldRepaint(covariant _DialLinePainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.radius != radius || oldDelegate.dotColor != dotColor;
  }
}

class _ScheduleConditionCard extends StatelessWidget {
  const _ScheduleConditionCard({required this.timeLabel});

  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'If',
                style: TextStyle(
                  fontSize: 22,
                  color: Color(0xFF191919),
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              const Spacer(),
              const _CirclePlusButton(),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Text(
                'When any condition is met',
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF6F6F74),
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down, color: Color(0xFF6F6F74), size: 18),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFF41B25E),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.access_time, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeLabel,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Color(0xFF191919),
                        fontWeight: FontWeight.w600,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Every Day',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF6F6F74),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.close, color: Color(0xFFFF3B30), size: 24),
                splashRadius: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScheduleTaskCard extends StatelessWidget {
  const _ScheduleTaskCard({
    required this.onOpenAddTask,
    required this.selectedTask,
  });

  final VoidCallback onOpenAddTask;
  final _SelectedScheduleTask? selectedTask;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Then',
                style: TextStyle(
                  fontSize: 22,
                  color: Color(0xFF191919),
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onOpenAddTask,
                child: _CirclePlusButton(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton(
              onPressed: onOpenAddTask,
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                side: const BorderSide(color: Color(0xFFCDCED2)),
              ),
              child: const Text(
                'Add Task',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF191919),
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
            ),
          ),
          if (selectedTask != null) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(selectedTask!.icon, color: selectedTask!.iconColor, size: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedTask!.title,
                        style: const TextStyle(
                          fontSize: 17,
                          color: Color(0xFF191919),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selectedTask!.subtitle,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF6F6F74),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.close, color: Color(0xFFFF3B30), size: 24),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ScheduleAddTaskBottomSheet extends StatelessWidget {
  const _ScheduleAddTaskBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 46,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE4E4E7),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Add Task',
              style: TextStyle(
                fontSize: 44,
                color: Color(0xFF191919),
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
            const SizedBox(height: 20),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
            const _ScheduleTaskOptionRow(
              icon: Icons.work_outline,
              iconColor: Color(0xFF2C99EA),
              title: 'Control Single Device',
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0), indent: 64),
            _ScheduleTaskOptionRow(
              icon: Icons.check_box,
              iconColor: Color(0xFF4AAF55),
              title: 'Select Smart Scene',
              onTap: () {
                Navigator.pop(
                  context,
                  const _SelectedScheduleTask(
                    title: 'Turn ON All the Lights',
                    subtitle: 'Automation: Enable',
                    icon: Icons.wb_sunny,
                    iconColor: Color(0xFFFF9800),
                  ),
                );
              },
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0), indent: 64),
            const _ScheduleTaskOptionRow(
              icon: Icons.shield,
              iconColor: Color(0xFF9234B8),
              title: 'Change Arm Mode',
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0), indent: 64),
            const _ScheduleTaskOptionRow(
              icon: Icons.notifications,
              iconColor: Color(0xFFFF453A),
              title: 'Send Notification',
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0), indent: 64),
            _ScheduleTaskOptionRow(
              icon: Icons.access_time,
              iconColor: Color(0xFF6B8796),
              title: 'Delay the Action',
              onTap: () async {
                final task = await Navigator.push<_SelectedScheduleTask>(
                  context,
                  MaterialPageRoute(builder: (_) => const DelayTheActionScreen()),
                );
                if (context.mounted && task != null) {
                  Navigator.pop(context, task);
                }
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _ScheduleTaskOptionRow extends StatelessWidget {
  const _ScheduleTaskOptionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF191919),
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF191919), size: 24),
          ],
        ),
      ),
    );
  }
}

class _SelectedScheduleTask {
  const _SelectedScheduleTask({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
}

class DelayTheActionScreen extends StatefulWidget {
  const DelayTheActionScreen({super.key});

  @override
  State<DelayTheActionScreen> createState() => _DelayTheActionScreenState();
}

class _DelayTheActionScreenState extends State<DelayTheActionScreen> {
  int _hours = 0;
  int _minutes = 15;
  int _seconds = 30;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Delay the Action',
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                Container(
                  height: 420,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DelayPickerColumn(
                          value: _hours,
                          max: 23,
                          unit: 'h',
                          onChanged: (v) => setState(() => _hours = v),
                        ),
                      ),
                      Expanded(
                        child: _DelayPickerColumn(
                          value: _minutes,
                          max: 59,
                          unit: 'm',
                          onChanged: (v) => setState(() => _minutes = v),
                        ),
                      ),
                      Expanded(
                        child: _DelayPickerColumn(
                          value: _seconds,
                          max: 59,
                          unit: 's',
                          onChanged: (v) => setState(() => _seconds = v),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _BottomPrimaryButton(
            title: 'Continue',
            onPressed: () {
              Navigator.pop(
                context,
                _SelectedScheduleTask(
                  title: 'Delay the Action',
                  subtitle: '${_hours}h ${_minutes}m ${_seconds}s',
                  icon: Icons.access_time_filled,
                  iconColor: const Color(0xFF6B8796),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DelayPickerColumn extends StatelessWidget {
  const _DelayPickerColumn({
    required this.value,
    required this.max,
    required this.unit,
    required this.onChanged,
  });

  final int value;
  final int max;
  final String unit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 26),
        Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 20), color: const Color(0xFFE6E6EA)),
        Expanded(
          child: CupertinoPicker(
            itemExtent: 138,
            scrollController: FixedExtentScrollController(initialItem: value),
            onSelectedItemChanged: onChanged,
            selectionOverlay: const SizedBox.shrink(),
            children: List.generate(
              max + 1,
              (index) => Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$index',
                      style: TextStyle(
                        fontSize: 24,
                        color: index == value ? const Color(0xFF191919) : const Color(0xFF8D8D93),
                        fontWeight: index == value ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      unit,
                      style: TextStyle(
                        fontSize: 24,
                        color: index == value ? const Color(0xFF6F6F74) : const Color(0xFFB8B8BE),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 20), color: const Color(0xFFE6E6EA)),
        const SizedBox(height: 26),
      ],
    );
  }
}

class _CirclePlusButton extends StatelessWidget {
  const _CirclePlusButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xFF3F5CFF),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.add, color: Colors.white, size: 24),
    );
  }
}

class _BottomPrimaryButton extends StatelessWidget {
  const _BottomPrimaryButton({
    required this.title,
    required this.onPressed,
    this.color = const Color(0xFF3F5CFF),
  });

  final String title;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE5E5EA))),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.41,
              ),
            ),
          ),
        ),
      ),
    );
  }
}