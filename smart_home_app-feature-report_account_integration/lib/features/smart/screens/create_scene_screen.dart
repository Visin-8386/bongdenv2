import 'package:flutter/material.dart';
import 'location_changes_screens.dart';
import 'schedule_time_screens.dart';
import 'smart_screens.dart';
import 'tap_to_run_scene_screens.dart';

class CreateSceneScreen extends StatelessWidget {
  const CreateSceneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.of(context).pop(),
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
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                children: [
                  _buildOption(
                    context: context,
                    icon: Icons.touch_app_rounded,
                    iconColor: const Color(0xFF4159E6),
                    title: 'Tap-to-Run',
                    subtitle: 'Example: Turn on all the lights in the living room in one tap.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TapToRunCreateSceneScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _buildOption(
                    context: context,
                    icon: Icons.wb_sunny_rounded,
                    iconColor: const Color(0xFFFF9500),
                    title: 'When Weather Changes',
                    subtitle: 'Example: When the surrounding temperature is more than 25°C.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WeatherChangesScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _buildOption(
                    context: context,
                    icon: Icons.location_on_rounded,
                    iconColor: const Color(0xFFFF3B30),
                    title: 'When Location Changes',
                    subtitle: 'Example: When you get home or leave the house.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WhenLocationChangesScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _buildOption(
                    context: context,
                    icon: Icons.access_time_filled_rounded,
                    iconColor: const Color(0xFF34C759),
                    title: 'Schedule Time',
                    subtitle: 'Example: When it\'s 08:00 AM, when it\'s morning, when it\'s evening.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ScheduleTimeHourScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _buildOption(
                    context: context,
                    icon: Icons.business_center_rounded,
                    iconColor: const Color(0xFF32ADE6),
                    title: 'When Device Status Changes',
                    subtitle: 'Example: When an unusual activity is detected.',
                    onTap: () {},
                  ),
                  _buildDivider(),
                  _buildOption(
                    context: context,
                    icon: Icons.shield_rounded,
                    iconColor: const Color(0xFFAF52DE),
                    title: 'Change Arm Mode',
                    subtitle: 'Example: Disarmed, arm stay, or arm away via gateway.',
                    onTap: () {},
                  ),
                  _buildDivider(),
                  _buildOption(
                    context: context,
                    icon: Icons.access_alarms_rounded,
                    iconColor: const Color(0xFFFF453A),
                    title: 'When Alarm Triggered',
                    subtitle: 'Example: When a fire alarm or emergency alarm is triggered.',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF191919),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8A8A8D),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFFA1A1A5),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF3F4F6),
      indent: 76,
      endIndent: 16,
    );
  }
}
