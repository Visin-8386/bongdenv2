import 'package:flutter/material.dart';

import 'smart_management_screens.dart';

class SmartScreen extends StatefulWidget {
  const SmartScreen({super.key, this.initialTab = 0});

  final int initialTab;

  // Global static list to mock persistence for the demo
  static final List<Map<String, dynamic>> initialAutomations = [
    {
      'title': 'Turn on the AC',
      'tasks': '1 task',
      'isActive': true,
      'type': 'automation',
      'icons': [
        {'icon': Icons.device_thermostat, 'color': const Color(0xFFFF3B30)},
        {'icon': Icons.water_drop_rounded, 'color': const Color(0xFF32ADE6)},
        {'isArrow': true},
        {'icon': Icons.ac_unit_rounded, 'color': const Color(0xFF32ADE6)},
      ],
    },
    {
      'title': 'Welcome Home Automation',
      'tasks': '1 task',
      'isActive': true,
      'type': 'automation',
      'icons': [
        {'icon': Icons.login_rounded, 'color': const Color(0xFF34C759)},
        {'isArrow': true},
        {'icon': Icons.wb_sunny_rounded, 'color': const Color(0xFFFF9500)},
      ],
    },
    {
      'title': 'Bedtime Bliss Automation',
      'tasks': '2 tasks',
      'isActive': true,
      'type': 'automation',
      'icons': [
        {'icon': Icons.access_time_filled_rounded, 'color': const Color(0xFF34C759)},
        {'isArrow': true},
        {'icon': Icons.access_time_filled_rounded, 'color': const Color(0xFF007AFF)},
        {'icon': Icons.wb_sunny_rounded, 'color': const Color(0xFFFF9500)},
      ],
    },
    {
      'title': 'Turn ON All the Lights',
      'tasks': '1 task',
      'isActive': true,
      'type': 'automation',
      'icons': [
        {'icon': Icons.access_time_filled_rounded, 'color': const Color(0xFF34C759)},
        {'isArrow': true},
        {'icon': Icons.wb_sunny_rounded, 'color': const Color(0xFFFF9500)},
      ],
    },
    {
      'title': 'Go to Office',
      'tasks': '1 task',
      'isActive': false,
      'type': 'automation',
      'icons': [
        {'icon': Icons.location_on, 'color': const Color(0xFFFF3B30)},
        {'isArrow': true},
        {'icon': Icons.business_center, 'color': const Color(0xFF5AC8FA)},
      ],
    },
    {
      'title': 'Bedtime Prep',
      'tasks': '2 tasks',
      'type': 'tap-to-run',
      'cardColor': const Color(0xFF2D9AE7),
      'cardIcon': Icons.nightlight_round,
    },
    {
      'title': 'Evening Chill',
      'tasks': '4 tasks',
      'type': 'tap-to-run',
      'cardColor': const Color(0xFF8CC255),
      'cardIcon': Icons.wb_sunny_outlined,
    },
    {
      'title': 'Boost Productivity',
      'tasks': '1 task',
      'type': 'tap-to-run',
      'cardColor': const Color(0xFF9F2DB5),
      'cardIcon': Icons.query_stats,
    },
    {
      'title': 'Get Energized',
      'tasks': '3 tasks',
      'type': 'tap-to-run',
      'cardColor': const Color(0xFFFF453A),
      'cardIcon': Icons.local_fire_department,
    },
    {
      'title': 'Home Office',
      'tasks': '2 tasks',
      'type': 'tap-to-run',
      'cardColor': const Color(0xFF1DB8CC),
      'cardIcon': Icons.home,
    },
    {
      'title': 'Reading Corner',
      'tasks': '4 tasks',
      'type': 'tap-to-run',
      'cardColor': const Color(0xFF7F5D4F),
      'cardIcon': Icons.menu_book,
    },
    {
      'title': 'Outdoor Party',
      'tasks': '3 tasks',
      'type': 'tap-to-run',
      'cardColor': const Color(0xFF6E8796),
      'cardIcon': Icons.celebration,
    },
  ];

  static void addAutomation(Map<String, dynamic> automation) {
    initialAutomations.insert(0, automation);
  }

  static void addTapToRun(Map<String, dynamic> tapToRun) {
    initialAutomations.insert(0, {
      ...tapToRun,
      'type': 'tap-to-run',
    });
  }

  static void removeScene(String title) {
    initialAutomations.removeWhere((scene) => scene['title'] == title);
  }

  static void reorderScenes({
    required String type,
    required int oldIndex,
    required int newIndex,
  }) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    final matching = initialAutomations.where((scene) {
      final sceneType = scene['type'] ?? 'automation';
      return sceneType == type;
    }).toList();

    if (oldIndex < 0 || oldIndex >= matching.length || newIndex < 0 || newIndex >= matching.length) {
      return;
    }

    final moved = matching.removeAt(oldIndex);
    matching.insert(newIndex, moved);

    var matchingCursor = 0;
    for (var index = 0; index < initialAutomations.length; index++) {
      final sceneType = initialAutomations[index]['type'] ?? 'automation';
      if (sceneType == type) {
        initialAutomations[index] = matching[matchingCursor++];
      }
    }
  }

  @override
  State<SmartScreen> createState() => _SmartScreenState();
}

class _SmartScreenState extends State<SmartScreen> {
  late int _selectedTab; // 0: Automation, 1: Tap-to-Run

  late List<Map<String, dynamic>> _automations;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _automations = SmartScreen.initialAutomations;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
        // Custom Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Row(
            children: [
              const Text(
                'My Home',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191919),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 28,
                color: Color(0xFF262626),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF191919),
                  size: 26,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LogsScreen()),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.grid_view_outlined,
                  color: Color(0xFF191919),
                  size: 26,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ManageSmartScenesScreen(initialTab: _selectedTab),
                    ),
                  ).then((_) => setState(() {}));
                },
              ),
            ],
          ),
        ),

        // Tabs
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 0),
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _selectedTab == 0
                            ? const Color(0xFF4159E6)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Automation',
                        style: TextStyle(
                          color: _selectedTab == 0
                              ? Colors.white
                              : const Color(0xFF191919),
                          fontWeight: _selectedTab == 0
                              ? FontWeight.w600
                              : FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 1),
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _selectedTab == 1
                            ? const Color(0xFF4159E6)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Tap-to-Run',
                        style: TextStyle(
                          color: _selectedTab == 1
                              ? Colors.white
                              : const Color(0xFF191919),
                          fontWeight: _selectedTab == 1
                              ? FontWeight.w600
                              : FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // List of Automations
        Expanded(
          child: Builder(
            builder: (context) {
              final filteredList = _automations.where((auto) {
                final type = auto['type'] ?? 'automation';
                if (_selectedTab == 0) return type == 'automation';
                return type == 'tap-to-run';
              }).toList();

              if (filteredList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _selectedTab == 0 ? Icons.auto_mode_rounded : Icons.touch_app_rounded,
                        size: 64,
                        color: const Color(0xFFE5E5EA),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _selectedTab == 0 ? 'No Automations Found' : 'No Tap-to-Runs Found',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF8A8A8D),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (_selectedTab == 1) {
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  itemCount: filteredList.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.86,
                  ),
                  itemBuilder: (context, index) {
                    final item = filteredList[index];
                    return _buildTapToRunCard(
                      title: item['title'] as String,
                      tasks: item['tasks'] as String,
                      color: item['cardColor'] as Color,
                      icon: item['cardIcon'] as IconData,
                    );
                  },
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  final automation = filteredList[index];

                  List<Widget> iconRowWidgets = [];
                  for (var iconInfo in automation['icons']) {
                    if (iconInfo['isArrow'] == true) {
                      iconRowWidgets.add(const Icon(Icons.arrow_forward_rounded,
                          color: Color(0xFF8A8A8D), size: 14));
                    } else {
                      iconRowWidgets.add(Icon(iconInfo['icon'] as IconData,
                          color: iconInfo['color'] as Color, size: 18));
                    }
                    iconRowWidgets.add(const SizedBox(width: 8));
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildAutomationCard(
                      title: automation['title'] as String,
                      tasks: automation['tasks'] as String,
                      isActive: automation['isActive'] as bool,
                      iconRow: iconRowWidgets,
                      onToggle: (val) {
                        setState(() {
                          automation['isActive'] = val;
                        });
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
    );
  }

  Widget _buildAutomationCard({
    required String title,
    required String tasks,
    required bool isActive,
    required List<Widget> iconRow,
    required ValueChanged<bool> onToggle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF191919),
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFFA1A1A5),
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            tasks,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF8A8A8D),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ...iconRow,
              const Spacer(),
              Switch(
                value: isActive,
                onChanged: onToggle,
                activeColor: Colors.white,
                activeTrackColor: const Color(0xFF4159E6),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFE5E5EA),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTapToRunCard({
    required String title,
    required String tasks,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const Spacer(),
              const Icon(Icons.chevron_right, color: Colors.white, size: 32),
            ],
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tasks,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Screen 3: When Weather Changes ---

class WeatherChangesScreen extends StatelessWidget {
  const WeatherChangesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'When Weather Changes',
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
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
            child: Column(
              children: [
                _buildWeatherOption(
                  icon: Icons.device_thermostat,
                  iconColor: const Color(0xFFFF3B30),
                  title: 'Temperature',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TemperatureScreen(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF3F4F6),
                  indent: 56,
                  endIndent: 16,
                ),
                _buildWeatherOption(
                  icon: Icons.water_drop,
                  iconColor: const Color(0xFF32ADE6),
                  title: 'Humidity',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HumidityScreen(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF3F4F6),
                  indent: 56,
                  endIndent: 16,
                ),
                _buildWeatherOption(
                  icon: Icons.wb_sunny,
                  iconColor: const Color(0xFFFF9500),
                  title: 'Weather',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WeatherConditionScreen(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF3F4F6),
                  indent: 56,
                  endIndent: 16,
                ),
                _buildWeatherOption(
                  icon: Icons.brightness_5,
                  iconColor: const Color(0xFFFFCC00),
                  title: 'Sunrise / Sunset',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SunriseSunsetScreen(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF3F4F6),
                  indent: 56,
                  endIndent: 16,
                ),
                _buildWeatherOption(
                  icon: Icons.air,
                  iconColor: const Color(0xFF8E8E93),
                  title: 'Wind Speed',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WindSpeedScreen(),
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

  Widget _buildWeatherOption({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF191919),
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFA1A1A5), size: 24),
          ],
        ),
      ),
    );
  }
}

// --- Screen 4: Temperature ---

class TemperatureScreen extends StatefulWidget {
  const TemperatureScreen({super.key});

  @override
  State<TemperatureScreen> createState() => _TemperatureScreenState();
}

class _TemperatureScreenState extends State<TemperatureScreen> {
  int _selectedOperator = 2; // 0: <, 1: =, 2: >
  double _temperature = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Temperature',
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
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
                  child: Column(
                    children: [
                      // Location
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFF191919),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Location',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF191919),
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'New York City',
                            style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF191919),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right,
                            color: Color(0xFFA1A1A5),
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Segmented Control
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            _buildSegmentBtn('<', 0),
                            _buildSegmentBtn('=', 1),
                            _buildSegmentBtn('>', 2),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),

                      // Large Temperature Text
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_temperature.toInt()}',
                            style: const TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF191919),
                              height: 1,
                            ),
                          ),
                          const Text(
                            '°C',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF8A8A8D),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),

                      // Slider
                      SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 8,
                          activeTrackColor: const Color(0xFF4159E6),
                          inactiveTrackColor: const Color(0xFFE5E5EA),
                          thumbColor: Colors.white,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 12,
                            elevation: 2,
                          ),
                          overlayColor: const Color(
                            0xFF4159E6,
                          ).withOpacity(0.1),
                        ),
                        child: Slider(
                          value: _temperature,
                          min: -50,
                          max: 50,
                          onChanged: (val) {
                            setState(() => _temperature = val);
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            '-50°C',
                            style: TextStyle(
                              color: Color(0xFF8A8A8D),
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '50°C',
                            style: TextStyle(
                              color: Color(0xFF8A8A8D),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Button
          Container(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateSceneDetailsScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4159E6),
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
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentBtn(String label, int index) {
    final isSelected = _selectedOperator == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedOperator = index),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4159E6) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : const Color(0xFF191919),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Screen 5: Create Scene Details ---

class CreateSceneDetailsScreen extends StatelessWidget {
  const CreateSceneDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                // "If" Section
                Row(
                  children: [
                    const Text(
                      'If',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF191919),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        _showAddConditionModal(context);
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4159E6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    Text(
                      'When any condition is met',
                      style: TextStyle(fontSize: 13, color: Color(0xFF8A8A8D)),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF8A8A8D),
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.device_thermostat,
                            color: Color(0xFFFF3B30),
                            size: 28,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Temperature: > 20°C',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF191919),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'New York City',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF8A8A8D),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.close,
                            color: Color(0xFFFF3B30),
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFF3F4F6),
                        indent: 44,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(
                            Icons.water_drop,
                            color: Color(0xFF32ADE6),
                            size: 28,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Humidity: Dry',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF191919),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'New York City',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF8A8A8D),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.close,
                            color: Color(0xFFFF3B30),
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // "Then" Section
                Row(
                  children: [
                    const Text(
                      'Then',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF191919),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        _showAddTaskModal(context);
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4159E6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: Row(
                    children: [
                      const Icon(
                        Icons.ac_unit,
                        color: Color(0xFF32ADE6),
                        size: 28,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Air Conditioner',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF191919),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Living Room - Function: ON',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF8A8A8D),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.close,
                        color: Color(0xFFFF3B30),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Button
          Container(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  _showSceneNameModal(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4159E6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Save',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddConditionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E5E5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Add Condition',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191919),
                ),
              ),
              const SizedBox(height: 24),
              _buildConditionOption(
                icon: Icons.touch_app,
                iconColor: const Color(0xFF4159E6),
                title: 'Tap-to-Run',
                trailingIcon: Icons.info_outline_rounded,
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.wb_sunny,
                iconColor: const Color(0xFFFF9500),
                title: 'When Weather Changes',
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.location_on,
                iconColor: const Color(0xFFFF3B30),
                title: 'When Location Changes',
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.access_time_filled,
                iconColor: const Color(0xFF34C759),
                title: 'Schedule Time',
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.business_center,
                iconColor: const Color(0xFF5AC8FA),
                title: 'When Device Status Changes',
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.verified_user,
                iconColor: const Color(0xFFAF52DE),
                title: 'Change Arm Mode',
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.access_alarms,
                iconColor: const Color(0xFFFF3B30),
                title: 'When Alarm Triggered',
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddTaskModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E5E5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Add Task',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191919),
                ),
              ),
              const SizedBox(height: 24),
              _buildConditionOption(
                icon: Icons.business_center,
                iconColor: const Color(0xFF5AC8FA),
                title: 'Control Single Device',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ControlSingleDeviceScreen(),
                    ),
                  );
                },
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.verified,
                iconColor: const Color(0xFF34C759),
                title: 'Select Smart Scene',
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.verified_user,
                iconColor: const Color(0xFFAF52DE),
                title: 'Change Arm Mode',
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.notifications,
                iconColor: const Color(0xFFFF3B30),
                title: 'Send Notification',
              ),
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF3F4F6),
                indent: 64,
              ),
              _buildConditionOption(
                icon: Icons.access_time_filled,
                iconColor: const Color(0xFF8E8E93),
                title: 'Delay the Action',
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSceneNameModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 32,
            left: 24,
            right: 24,
            top: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E5E5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Scene Name',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191919),
                ),
              ),
              Builder(
                builder: (modalContext) {
                  final nameController = TextEditingController(text: 'Turn on the AC');
                  return Column(
                    children: [
                      TextField(
                        autofocus: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF2F2F7),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          hintText: 'Enter scene name',
                        ),
                        controller: nameController,
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: TextButton(
                                onPressed: () => Navigator.pop(modalContext),
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0xFFF2F2F7),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: Color(0xFF4159E6),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () {
                                  SmartScreen.addAutomation({
                                    'title': nameController.text.trim().isEmpty
                                        ? 'New Scene'
                                        : nameController.text.trim(),
                                    'tasks': '1 task',
                                    'isActive': true,
                                    'icons': [
                                      {'icon': Icons.device_thermostat, 'color': const Color(0xFFFF3B30)},
                                      {'isArrow': true},
                                      {'icon': Icons.ac_unit, 'color': const Color(0xFF32ADE6)},
                                    ],
                                  });
                                  Navigator.pop(modalContext); // Modal
                                  Navigator.pop(context); // Details
                                  Navigator.pop(context); // Temp
                                  Navigator.pop(context); // Weather
                                  Navigator.pop(context); // Create Scene Start
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4159E6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Save',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConditionOption({
    required IconData icon,
    required Color iconColor,
    required String title,
    IconData trailingIcon = Icons.chevron_right,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF191919),
                ),
              ),
            ),
            Icon(trailingIcon, color: const Color(0xFFA1A1A5), size: 24),
          ],
        ),
      ),
    );
  }
}

// --- Screen 6: Control Single Device ---

class ControlSingleDeviceScreen extends StatelessWidget {
  const ControlSingleDeviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Control Single Device',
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
          // Upper Categories
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCategoryCard(
                  Icons.lightbulb_outline,
                  'Lightning',
                  '12 lights',
                  const Color(0xFFFF9500).withOpacity(0.05),
                ),
                _buildCategoryCard(
                  Icons.videocam_outlined,
                  'Cameras',
                  '8 cameras',
                  const Color(0xFFAF52DE).withOpacity(0.05),
                ),
                _buildCategoryCard(
                  Icons.electrical_services_outlined,
                  'Electrical',
                  '6 devices',
                  const Color(0xFFFF3B30).withOpacity(0.05),
                ),
              ],
            ),
          ),

          // Room Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('All Rooms (37)', false),
                const SizedBox(width: 12),
                _buildFilterChip('Living Room (8)', true),
                const SizedBox(width: 12),
                _buildFilterChip('Bedroom', false),
              ],
            ),
          ),

          // Device List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildDeviceItem(
                  Icons.lightbulb,
                  'Smart Lamp',
                  'Living Room',
                  context,
                ),
                _buildDeviceItem(
                  Icons.videocam_outlined,
                  'Smart V1 CCTV',
                  'Living Room',
                  context,
                ),
                _buildDeviceItem(
                  Icons.speaker,
                  'Stereo Speaker',
                  'Living Room',
                  context,
                ),
                _buildDeviceItem(
                  Icons.router,
                  'Router',
                  'Living Room',
                  context,
                ),
                _buildDeviceItem(
                  Icons.ac_unit,
                  'Air Conditioner',
                  'Living Room',
                  context,
                  isSelectable: true,
                ),
                _buildDeviceItem(
                  Icons.videocam,
                  'Smart Webcam',
                  'Living Room',
                  context,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    IconData icon,
    String title,
    String count,
    Color bgColor,
  ) {
    return Container(
      width: 108,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: bgColor.withOpacity(1), size: 28),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          Text(
            count,
            style: const TextStyle(color: Color(0xFF8A8A8D), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF4159E6) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? const Color(0xFF4159E6) : const Color(0xFFE5E5EA),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF191919),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildDeviceItem(
    IconData icon,
    String title,
    String room,
    BuildContext context, {
    bool isSelectable = false,
  }) {
    return InkWell(
      onTap: () {
        if (isSelectable) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SelectFunctionScreen()),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFF191919).withOpacity(0.5),
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    room,
                    style: const TextStyle(
                      color: Color(0xFF8A8A8D),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFA1A1A5)),
          ],
        ),
      ),
    );
  }
}

// --- Screen 7: Select Function ---

class SelectFunctionScreen extends StatefulWidget {
  const SelectFunctionScreen({super.key});

  @override
  State<SelectFunctionScreen> createState() => _SelectFunctionScreenState();
}

class _SelectFunctionScreenState extends State<SelectFunctionScreen> {
  bool _isOn = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Select Function',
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.ac_unit,
                    color: Color(0xFF191919),
                    size: 80,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Air Conditioner',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
                const Text(
                  'Living Room',
                  style: TextStyle(color: Color(0xFF8A8A8D), fontSize: 16),
                ),
                const Spacer(),
                const Divider(height: 1, indent: 40, endIndent: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      _buildRadioOption(
                        'ON',
                        _isOn,
                        () => setState(() => _isOn = true),
                      ),
                      _buildRadioOption(
                        'OFF',
                        !_isOn,
                        () => setState(() => _isOn = false),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4159E6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'OK',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF4159E6)
                      : const Color(0xFFC7C7CC),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4159E6),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Screen 6: Humidity ---

class HumidityScreen extends StatefulWidget {
  const HumidityScreen({super.key});

  @override
  State<HumidityScreen> createState() => _HumidityScreenState();
}

class _HumidityScreenState extends State<HumidityScreen> {
  String _selectedOption = 'Dry';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Humidity',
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                  child: Column(
                    children: [
                      _buildLocationHeader(),
                      const SizedBox(height: 24),
                      _buildRadioOption('Dry'),
                      _buildRadioOption('Comfortable'),
                      _buildRadioOption('Moist'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildContinueButton(),
        ],
      ),
    );
  }

  Widget _buildLocationHeader() {
    return Row(
      children: [
        const Icon(Icons.location_on_outlined, color: Color(0xFF191919), size: 20),
        const SizedBox(width: 8),
        const Text(
          'Location',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919)),
        ),
        const Spacer(),
        const Text('New York City', style: TextStyle(fontSize: 15, color: Color(0xFF191919))),
        const SizedBox(width: 8),
        const Icon(Icons.chevron_right, color: Color(0xFFA1A1A5), size: 20),
      ],
    );
  }

  Widget _buildRadioOption(String label) {
    final isSelected = _selectedOption == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedOption = label),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF4159E6) : const Color(0xFFA1A1A5),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4159E6),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF191919),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateSceneDetailsScreen()),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4159E6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            elevation: 0,
          ),
          child: const Text(
            'Continue',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// --- Screen 7: WeatherCondition ---

class WeatherConditionScreen extends StatefulWidget {
  const WeatherConditionScreen({super.key});

  @override
  State<WeatherConditionScreen> createState() => _WeatherConditionScreenState();
}

class _WeatherConditionScreenState extends State<WeatherConditionScreen> {
  String _selectedOption = 'Rainy';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Weather',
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                  child: Column(
                    children: [
                      _buildLocationHeader(),
                      const SizedBox(height: 24),
                      _buildRadioOption('Sunny'),
                      _buildRadioOption('Cloudy'),
                      _buildRadioOption('Rainy'),
                      _buildRadioOption('Snowy'),
                      _buildRadioOption('Hazy'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildContinueButton(),
        ],
      ),
    );
  }

  Widget _buildLocationHeader() {
    return Row(
      children: [
        const Icon(Icons.location_on_outlined, color: Color(0xFF191919), size: 20),
        const SizedBox(width: 8),
        const Text(
          'Location',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919)),
        ),
        const Spacer(),
        const Text('New York City', style: TextStyle(fontSize: 15, color: Color(0xFF191919))),
        const SizedBox(width: 8),
        const Icon(Icons.chevron_right, color: Color(0xFFA1A1A5), size: 20),
      ],
    );
  }

  Widget _buildRadioOption(String label) {
    final isSelected = _selectedOption == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedOption = label),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF4159E6) : const Color(0xFFA1A1A5),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4159E6),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF191919),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateSceneDetailsScreen()),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4159E6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            elevation: 0,
          ),
          child: const Text(
            'Continue',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// --- Screen 8: Sunrise / Sunset ---

class SunriseSunsetScreen extends StatefulWidget {
  const SunriseSunsetScreen({super.key});

  @override
  State<SunriseSunsetScreen> createState() => _SunriseSunsetScreenState();
}

class _SunriseSunsetScreenState extends State<SunriseSunsetScreen> {
  String _selectedOption = 'Sunset';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Sunrise / Sunset',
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                  child: Column(
                    children: [
                      _buildLocationHeader(),
                      const SizedBox(height: 24),
                      _buildRadioOption('Sunset'),
                      _buildRadioOption('Sunrise'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildContinueButton(),
        ],
      ),
    );
  }

  Widget _buildLocationHeader() {
    return Row(
      children: [
        const Icon(Icons.location_on_outlined, color: Color(0xFF191919), size: 20),
        const SizedBox(width: 8),
        const Text(
          'Location',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919)),
        ),
        const Spacer(),
        const Text('New York City', style: TextStyle(fontSize: 15, color: Color(0xFF191919))),
        const SizedBox(width: 8),
        const Icon(Icons.chevron_right, color: Color(0xFFA1A1A5), size: 20),
      ],
    );
  }

  Widget _buildRadioOption(String label) {
    final isSelected = _selectedOption == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedOption = label),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF4159E6) : const Color(0xFFA1A1A5),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4159E6),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF191919),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateSceneDetailsScreen()),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4159E6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            elevation: 0,
          ),
          child: const Text(
            'Continue',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// --- Screen 9: Wind Speed ---

class WindSpeedScreen extends StatefulWidget {
  const WindSpeedScreen({super.key});

  @override
  State<WindSpeedScreen> createState() => _WindSpeedScreenState();
}

class _WindSpeedScreenState extends State<WindSpeedScreen> {
  int _selectedOperator = 2; // 0: <, 1: =, 2: >
  double _windSpeed = 45;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Wind Speed',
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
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
                  child: Column(
                    children: [
                      _buildLocationHeader(),
                      const SizedBox(height: 24),
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            _buildSegmentBtn('<', 0),
                            _buildSegmentBtn('=', 1),
                            _buildSegmentBtn('>', 2),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${_windSpeed.toInt()}',
                            style: const TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF191919),
                              height: 1,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 12, left: 4),
                            child: Text(
                              'm/s',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF8A8A8D),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),
                      SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 8,
                          activeTrackColor: const Color(0xFF4159E6),
                          inactiveTrackColor: const Color(0xFFE5E5EA),
                          thumbColor: Colors.white,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12, elevation: 2),
                          overlayColor: const Color(0xFF4159E6).withOpacity(0.1),
                        ),
                        child: Slider(
                          value: _windSpeed,
                          min: 0,
                          max: 62,
                          onChanged: (val) => setState(() => _windSpeed = val),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('0 m/s', style: TextStyle(color: Color(0xFF8A8A8D), fontSize: 13)),
                          Text('62 m/s', style: TextStyle(color: Color(0xFF8A8A8D), fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildContinueButton(),
        ],
      ),
    );
  }

  Widget _buildLocationHeader() {
    return Row(
      children: [
        const Icon(Icons.location_on_outlined, color: Color(0xFF191919), size: 20),
        const SizedBox(width: 8),
        const Text(
          'Location',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF191919)),
        ),
        const Spacer(),
        const Text('New York City', style: TextStyle(fontSize: 15, color: Color(0xFF191919))),
        const SizedBox(width: 8),
        const Icon(Icons.chevron_right, color: Color(0xFFA1A1A5), size: 20),
      ],
    );
  }

  Widget _buildSegmentBtn(String label, int index) {
    final isSelected = _selectedOperator == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedOperator = index),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4159E6) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : const Color(0xFF191919),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateSceneDetailsScreen()),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4159E6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            elevation: 0,
          ),
          child: const Text(
            'Continue',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
