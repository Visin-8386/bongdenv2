import 'package:flutter/material.dart';

import '../../home/screens/home_screen.dart';
import 'smart_screens.dart';

class TapToRunCreateSceneScreen extends StatefulWidget {
  const TapToRunCreateSceneScreen({super.key});

  @override
  State<TapToRunCreateSceneScreen> createState() => _TapToRunCreateSceneScreenState();
}

class _TapToRunCreateSceneScreenState extends State<TapToRunCreateSceneScreen> {
  _TapToRunActionTask? _selectedTask;
  _TapToRunStyle _style = const _TapToRunStyle(
    color: Color(0xFFFFA320),
    icon: Icons.wb_sunny,
  );

  void _openAddTaskSheet() {
    showModalBottomSheet<_TapToRunActionTask>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _TapToRunAddTaskBottomSheet(),
    ).then((task) {
      if (task != null && mounted) {
        setState(() => _selectedTask = task);
      }
    });
  }

  void _openStyleSheet() {
    showModalBottomSheet<_TapToRunStyle>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TapToRunStyleBottomSheet(initialStyle: _style),
    ).then((style) {
      if (style != null && mounted) {
        setState(() => _style = style);
      }
    });
  }

  void _showSceneNameSheet() {
    final controller = TextEditingController(text: 'Outdoor Party');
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
                            _saveTapToRunAndGoSmart(controller.text);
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

  void _saveTapToRunAndGoSmart(String sceneName) {
    final title = sceneName.trim().isEmpty ? 'Outdoor Party' : sceneName.trim();

    SmartScreen.addTapToRun({
      'title': title,
      'tasks': '3 tasks',
      'cardColor': _style.color,
      'cardIcon': _style.icon,
    });

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const HomeScreen(initialBottomNav: 1, initialSmartTab: 1),
      ),
      (route) => false,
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
                _ConditionCard(onAddCondition: () {}),
                const SizedBox(height: 16),
                _ThenCard(selectedTask: _selectedTask, onAddTask: _openAddTaskSheet),
                const SizedBox(height: 16),
                _StyleCard(style: _style, onTap: _openStyleSheet),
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
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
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

class _ConditionCard extends StatelessWidget {
  const _ConditionCard({required this.onAddCondition});

  final VoidCallback onAddCondition;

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
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF191919)),
              ),
              const Spacer(),
              _PlusButton(onTap: onAddCondition),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.touch_app_rounded, color: Color(0xFF3F5CFF), size: 40),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Launch Tap-to-Run',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF191919)),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'One tap to execute commands',
                      style: TextStyle(fontSize: 16, color: Color(0xFF6F6F74)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.close, color: Color(0xFFFF5A52), size: 36),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThenCard extends StatelessWidget {
  const _ThenCard({required this.selectedTask, required this.onAddTask});

  final _TapToRunActionTask? selectedTask;
  final VoidCallback onAddTask;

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
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF191919)),
              ),
              const Spacer(),
              _PlusButton(onTap: onAddTask),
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
                onPressed: onAddTask,
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  side: const BorderSide(color: Color(0xFFCDCED2)),
                ),
                child: const Text(
                  'Add Task',
                  style: TextStyle(fontSize: 18, color: Color(0xFF191919), fontWeight: FontWeight.w500),
                ),
              ),
            )
          else
            Row(
              children: [
                Icon(selectedTask!.icon, color: selectedTask!.iconColor, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedTask!.title,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF191919)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        selectedTask!.subtitle,
                        style: const TextStyle(fontSize: 16, color: Color(0xFF6F6F74)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.close, color: Color(0xFFFF5A52), size: 36),
              ],
            ),
        ],
      ),
    );
  }
}

class _StyleCard extends StatelessWidget {
  const _StyleCard({required this.style, required this.onTap});

  final _TapToRunStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 82,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            const Text(
              'Style',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Color(0xFF191919)),
            ),
            const Spacer(),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: style.color, shape: BoxShape.circle),
              child: Icon(style.icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.chevron_right, color: Color(0xFF191919), size: 34),
          ],
        ),
      ),
    );
  }
}

class _PlusButton extends StatelessWidget {
  const _PlusButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(color: Color(0xFF3F5CFF), shape: BoxShape.circle),
        child: const Icon(Icons.add, color: Colors.white, size: 24),
      ),
    );
  }
}

class _TapToRunAddTaskBottomSheet extends StatelessWidget {
  const _TapToRunAddTaskBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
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
              style: TextStyle(fontSize: 22, color: Color(0xFF191919), fontWeight: FontWeight.w700),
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
              onTap: () {
                Navigator.pop(
                  context,
                  const _TapToRunActionTask(
                    title: 'Turn ON All the Lights',
                    subtitle: 'Automation: Enable',
                    icon: Icons.wb_sunny,
                    iconColor: Color(0xFFFF9800),
                  ),
                );
              },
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

class _TapToRunActionTask {
  const _TapToRunActionTask({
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

class _TapToRunStyle {
  const _TapToRunStyle({required this.color, required this.icon});

  final Color color;
  final IconData icon;
}

class _TapToRunStyleBottomSheet extends StatefulWidget {
  const _TapToRunStyleBottomSheet({required this.initialStyle});

  final _TapToRunStyle initialStyle;

  @override
  State<_TapToRunStyleBottomSheet> createState() => _TapToRunStyleBottomSheetState();
}

class _TapToRunStyleBottomSheetState extends State<_TapToRunStyleBottomSheet> {
  int _selectedTab = 0;
  late Color _selectedColor;
  late IconData _selectedIcon;

  static const _colors = [
    Color(0xFF4361EE),
    Color(0xFFFF453A),
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF673AB7),
    Color(0xFF3F51B5),
    Color(0xFF2D8FE3),
    Color(0xFF1EA1E4),
    Color(0xFF1CB5C9),
    Color(0xFF0F9D94),
    Color(0xFF4CAF50),
    Color(0xFF8BC34A),
    Color(0xFFCDDC39),
    Color(0xFFFFE34D),
    Color(0xFFFEBB2E),
    Color(0xFFFFA320),
    Color(0xFFFF5A1F),
    Color(0xFF7F5D4F),
    Color(0xFF6E8796),
  ];

  static const _icons = [
    Icons.touch_app_rounded,
    Icons.wb_sunny,
    Icons.wb_twilight,
    Icons.access_time_filled,
    Icons.hourglass_bottom,
    Icons.water_drop,
    Icons.air,
    Icons.thermostat,
    Icons.sell_outlined,
    Icons.login_rounded,
    Icons.logout_rounded,
    Icons.nightlight_round,
    Icons.local_fire_department,
    Icons.menu_book,
    Icons.celebration,
    Icons.location_on,
    Icons.access_time,
    Icons.work_outline,
    Icons.verified_user,
    Icons.notifications,
    Icons.energy_savings_leaf,
    Icons.attach_money,
    Icons.play_circle_fill,
    Icons.settings,
    Icons.shopping_cart_outlined,
    Icons.shopping_bag_outlined,
    Icons.sports_esports,
    Icons.videocam,
    Icons.mail,
    Icons.favorite,
  ];

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialStyle.color;
    _selectedIcon = widget.initialStyle.icon;
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            ),
            child: Padding(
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
                    'Style',
                    style: TextStyle(fontSize: 22, color: Color(0xFF191919), fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 20),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
                  const SizedBox(height: 20),
                  Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _buildTab('Color', 0)),
                        Expanded(child: _buildTab('Icon', 1)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Flexible(
                    child: SingleChildScrollView(
                      child: _selectedTab == 0 ? _buildColorGrid() : _buildIconGrid(),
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
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEBEDF8),
                              foregroundColor: const Color(0xFF3F5CFF),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(29)),
                            ),
                            child: const Text('Cancel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 58,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(
                                context,
                                _TapToRunStyle(color: _selectedColor, icon: _selectedIcon),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3F5CFF),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(29)),
                            ),
                            child: const Text('OK', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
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
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF191919),
          ),
        ),
      ),
    );
  }

  Widget _buildColorGrid() {
    return Wrap(
      spacing: 22,
      runSpacing: 22,
      children: [
        for (final color in _colors)
          GestureDetector(
            onTap: () => setState(() => _selectedColor = color),
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: color == _selectedColor
                  ? const Icon(Icons.check, color: Colors.white, size: 28)
                  : null,
            ),
          ),
        Container(
          width: 58,
          height: 58,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                Colors.red,
                Colors.orange,
                Colors.yellow,
                Colors.green,
                Colors.cyan,
                Colors.blue,
                Colors.purple,
                Colors.red,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIconGrid() {
    return Wrap(
      spacing: 22,
      runSpacing: 18,
      children: [
        for (final icon in _icons)
          GestureDetector(
            onTap: () => setState(() => _selectedIcon = icon),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(
                icon,
                size: 32,
                color: icon == _selectedIcon ? _selectedColor : const Color(0xFF6C6C70),
              ),
            ),
          ),
      ],
    );
  }
}
