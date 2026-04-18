import 'package:flutter/material.dart';

import '../../home/screens/home_screen.dart';
import 'smart_screens.dart';

class WhenLocationChangesScreen extends StatelessWidget {
  const WhenLocationChangesScreen({super.key});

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
          'When Location Changes',
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _LocationOptionTile(
                  icon: Icons.login_rounded,
                  iconColor: const Color(0xFF34C759),
                  title: '“Arrive at” a Preset Location',
                  subtitle:
                      'Example: When I come home, turn on all the lights in the house.',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ArriveAtLocationScreen(
                          title: 'Arrive at',
                          triggerName: 'Arrive at',
                          triggerIcon: Icons.login_rounded,
                          triggerIconColor: Color(0xFF34C759),
                        ),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFEDEDF0),
                  indent: 68,
                  endIndent: 16,
                ),
                _LocationOptionTile(
                  icon: Icons.logout_rounded,
                  iconColor: const Color(0xFFFF3B30),
                  title: '“Leave” a Preset Location',
                  subtitle: 'Example: When I leave the house, turn off all devices.',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ArriveAtLocationScreen(
                          title: 'Leave',
                          triggerName: 'Leave',
                          triggerIcon: Icons.logout_rounded,
                          triggerIconColor: Color(0xFFFF3B30),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ArriveAtLocationScreen extends StatelessWidget {
  const ArriveAtLocationScreen({
    super.key,
    required this.title,
    required this.triggerName,
    required this.triggerIcon,
    required this.triggerIconColor,
  });

  final String title;
  final String triggerName;
  final IconData triggerIcon;
  final Color triggerIconColor;

  static const _address = '701 7th Ave, New York, 10036, USA';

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
        title: Text(
          title,
          style: const TextStyle(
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
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 382 / 522,
                        child: Image.asset(
                          'figma/71_Light_create scene - when location changes - arrive at.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE4E4E7).withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: _LocationMarker(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Address Details',
                  style: TextStyle(
                    fontSize: 17,
                    color: Color(0xFF191919),
                    fontWeight: FontWeight.w600,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    _address,
                    style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF191919),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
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
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateSceneLocationDetailsScreen(
                          triggerName: triggerName,
                          triggerIcon: triggerIcon,
                          triggerIconColor: triggerIconColor,
                          address: _address,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3F5CFF),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.41,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CreateSceneLocationDetailsScreen extends StatefulWidget {
  const CreateSceneLocationDetailsScreen({
    super.key,
    required this.triggerName,
    required this.triggerIcon,
    required this.triggerIconColor,
    required this.address,
  });

  final String triggerName;
  final IconData triggerIcon;
  final Color triggerIconColor;
  final String address;

  @override
  State<CreateSceneLocationDetailsScreen> createState() => _CreateSceneLocationDetailsScreenState();
}

class _CreateSceneLocationDetailsScreenState extends State<CreateSceneLocationDetailsScreen> {
  _SelectedSmartSceneTask? _selectedTask;

  void _saveSceneAndGoSmart(String sceneName) {
    final title = sceneName.trim().isEmpty ? 'Welcome Home Automation' : sceneName.trim();
    final actionIcon = _selectedTask?.icon ?? Icons.wb_sunny_rounded;
    final actionColor = _selectedTask?.iconColor ?? const Color(0xFFFF9500);

    SmartScreen.addAutomation({
      'title': title,
      'tasks': '1 task',
      'isActive': true,
      'type': 'automation',
      'icons': [
        {'icon': widget.triggerIcon, 'color': widget.triggerIconColor},
        {'isArrow': true},
        {'icon': actionIcon, 'color': actionColor},
      ],
    });

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen(initialBottomNav: 1)),
      (route) => false,
    );
  }

  Future<void> _openAddTaskSheet() async {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _AddTaskBottomSheet(
          onSelectSmartScene: () async {
            Navigator.pop(sheetContext);
            final result = await Navigator.push<_SelectedSmartSceneTask>(
              context,
              MaterialPageRoute(builder: (_) => const SelectSmartSceneScreen()),
            );
            if (result != null && mounted) {
              setState(() => _selectedTask = result);
            }
          },
        );
      },
    );
  }

  void _showSceneNameSheet() {
    final controller = TextEditingController(text: 'Welcome Home Automation');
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
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF191919),
                    height: 1,
                    letterSpacing: -0.41,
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
                _ConditionCard(
                  triggerName: widget.triggerName,
                  triggerIcon: widget.triggerIcon,
                  triggerIconColor: widget.triggerIconColor,
                  address: widget.address,
                ),
                const SizedBox(height: 24),
                _TaskCard(
                  selectedTask: _selectedTask,
                  onOpenAddTask: _openAddTaskSheet,
                ),
              ],
            ),
          ),
          SafeArea(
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
                  onPressed: _showSceneNameSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3A51C6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.41,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationOptionTile extends StatelessWidget {
  const _LocationOptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      color: Color(0xFF191919),
                      fontWeight: FontWeight.w600,
                      height: 1,
                      letterSpacing: -0.41,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF414141),
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                      letterSpacing: -0.41,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Padding(
              padding: EdgeInsets.only(top: 18),
              child: Icon(
                Icons.chevron_right,
                color: Color(0xFF191919),
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationMarker extends StatelessWidget {
  const _LocationMarker();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF4A6CFF).withValues(alpha: 0.14),
              border: Border.all(color: const Color(0xFF3F5CFF), width: 3),
            ),
          ),
          Icon(
            Icons.location_on,
            color: const Color(0xFF4A6CFF),
            size: 66,
            shadows: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF3F5CFF), width: 2),
            ),
            child: const Icon(Icons.person, color: Color(0xFF191919), size: 19),
          ),
        ],
      ),
    );
  }
}

class _ConditionCard extends StatelessWidget {
  const _ConditionCard({
    required this.triggerName,
    required this.triggerIcon,
    required this.triggerIconColor,
    required this.address,
  });

  final String triggerName;
  final IconData triggerIcon;
  final Color triggerIconColor;
  final String address;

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
                  letterSpacing: -0.41,
                ),
              ),
              const Spacer(),
              _CirclePlusButton(onTap: () {}),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Text(
                'When any condition is met',
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF414141),
                  letterSpacing: -0.41,
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down, color: Color(0xFF414141), size: 18),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(triggerIcon, color: triggerIconColor, size: 40),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      triggerName,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Color(0xFF191919),
                        fontWeight: FontWeight.w600,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      address,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF6F6F74),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.selectedTask,
    required this.onOpenAddTask,
  });

  final _SelectedSmartSceneTask? selectedTask;
  final VoidCallback onOpenAddTask;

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
                'Then',
                style: TextStyle(
                  fontSize: 22,
                  color: Color(0xFF191919),
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              const Spacer(),
              _CirclePlusButton(onTap: onOpenAddTask),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
          const SizedBox(height: 20),
          if (selectedTask == null)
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
            )
          else
            Row(
              children: [
                Icon(selectedTask!.icon, color: selectedTask!.iconColor, size: 30),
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
                IconButton(
                  onPressed: onOpenAddTask,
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

class _AddTaskBottomSheet extends StatelessWidget {
  const _AddTaskBottomSheet({required this.onSelectSmartScene});

  final VoidCallback onSelectSmartScene;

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
                fontSize: 38,
                color: Color(0xFF191919),
                fontWeight: FontWeight.w700,
                height: 1,
                letterSpacing: -0.41,
              ),
            ),
            const SizedBox(height: 20),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
            _TaskOptionRow(
              icon: Icons.work_outline,
              iconColor: const Color(0xFF2C99EA),
              title: 'Control Single Device',
              onTap: () {},
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0), indent: 64),
            _TaskOptionRow(
              icon: Icons.check_box,
              iconColor: const Color(0xFF4AAF55),
              title: 'Select Smart Scene',
              onTap: onSelectSmartScene,
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0), indent: 64),
            _TaskOptionRow(
              icon: Icons.shield,
              iconColor: const Color(0xFF9234B8),
              title: 'Change Arm Mode',
              onTap: () {},
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0), indent: 64),
            _TaskOptionRow(
              icon: Icons.notifications,
              iconColor: const Color(0xFFFF453A),
              title: 'Send Notification',
              onTap: () {},
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0), indent: 64),
            _TaskOptionRow(
              icon: Icons.access_time,
              iconColor: const Color(0xFF6B8796),
              title: 'Delay the Action',
              onTap: () {},
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _TaskOptionRow extends StatelessWidget {
  const _TaskOptionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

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
                  letterSpacing: -0.41,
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

class SelectSmartSceneScreen extends StatefulWidget {
  const SelectSmartSceneScreen({super.key});

  @override
  State<SelectSmartSceneScreen> createState() => _SelectSmartSceneScreenState();
}

class _SelectSmartSceneScreenState extends State<SelectSmartSceneScreen> {
  int _selectedTab = 0; // 0 automation, 1 tap-to-run
  String _selectedAutomation = 'Turn ON All the Lights';
  String _selectedTapToRun = 'Bedtime Prep';

  static const _automationItems = [
    ('Turn ON All the Lights', 'Start'),
    ('Go to Office', 'Stop'),
    ('Energy Saver Mode', 'Stop'),
    ('Work Mode Activate', 'Stop'),
    ('Movie Night Magic', 'Stop'),
    ('Guests Arriving', 'Stop'),
  ];

  static const _tapToRunItems = [
    ('Bedtime Prep', 'Stop', Color(0xFF2C99EA)),
    ('Evening Chill', 'Stop', Color(0xFF8BC34A)),
    ('Boost Productivity', 'Stop', Color(0xFF9C27B0)),
    ('Get Energized', 'Stop', Color(0xFFFF453A)),
    ('Home Office', 'Stop', Color(0xFF1CB5C9)),
    ('Reading Corner', 'Stop', Color(0xFF7F5D4F)),
  ];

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
          'Select Smart Scene',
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
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildTab('Automation', 0)),
                  Expanded(child: _buildTab('Tap-to-Run', 1)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 100),
              children: _selectedTab == 0 ? _buildAutomationList() : _buildTapToRunList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F5F7),
            border: Border(top: BorderSide(color: Color(0xFFE5E5EA))),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, _selectedTaskResult());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F5CFF),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text(
                'OK',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final selected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF3F5CFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF191919),
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.41,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildAutomationList() {
    return _automationItems.map((item) {
      final selected = _selectedAutomation == item.$1;
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InkWell(
          onTap: () => setState(() => _selectedAutomation = item.$1),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF191919),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          fontSize: 17,
                          color: Color(0xFF5C5C60),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? const Color(0xFF3F5CFF) : Colors.transparent,
                    border: Border.all(color: const Color(0xFF3F5CFF), width: 2.5),
                  ),
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildTapToRunList() {
    return _tapToRunItems.map((item) {
      final selected = _selectedTapToRun == item.$1;
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InkWell(
          onTap: () => setState(() => _selectedTapToRun = item.$1),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            decoration: BoxDecoration(
              color: item.$3,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          fontSize: 17,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? Colors.white : Colors.transparent,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: selected
                      ? const Icon(Icons.check, color: Color(0xFF191919), size: 16)
                      : null,
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  _SelectedSmartSceneTask _selectedTaskResult() {
    if (_selectedTab == 0) {
      return const _SelectedSmartSceneTask(
        title: 'Turn ON All the Lights',
        subtitle: 'Automation: Enable',
        icon: Icons.wb_sunny,
        iconColor: Color(0xFFFF9800),
      );
    }
    return _SelectedSmartSceneTask(
      title: _selectedTapToRun,
      subtitle: 'Tap-to-Run: Stop',
      icon: Icons.touch_app,
      iconColor: const Color(0xFF3F5CFF),
    );
  }
}

class _SelectedSmartSceneTask {
  const _SelectedSmartSceneTask({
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

class _CirclePlusButton extends StatelessWidget {
  const _CirclePlusButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFF3F5CFF),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 24),
      ),
    );
  }
}