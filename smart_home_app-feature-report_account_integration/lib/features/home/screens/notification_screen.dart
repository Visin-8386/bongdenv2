import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int _selectedTab = 0; // 0 for General, 1 for Smart Home

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notification',
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xFF191919)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9FB),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _selectedTab == 0
                              ? const Color(0xFF4159E6)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'General',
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
                        decoration: BoxDecoration(
                          color: _selectedTab == 1
                              ? const Color(0xFF4159E6)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Smart Home',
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

          // List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
              children: [
                const Text(
                  'Today',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF8A8A8A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                _buildNotificationItem(
                  icon: Icons.shield_outlined,
                  title: 'Account Security Alert \u{1F512}',
                  description:
                      'We\'ve noticed some unusual activity on your account. Please review your recent logins and update your password if necessary.',
                  time: '09:41 AM',
                  isUnread: true,
                ),
                const SizedBox(height: 24),
                _buildNotificationItem(
                  icon: Icons.info_outline,
                  title: 'System Update Available \u{1F4BB}',
                  description:
                      'A new system update is ready for installation. It includes performance improvements and bug fixes.',
                  time: '08:46 AM',
                  isUnread: true,
                ),
                const SizedBox(height: 32),

                const Text(
                  'Yesterday',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF8A8A8A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                _buildNotificationItem(
                  icon: Icons.lock_outline,
                  title: 'Password Reset Successful \u{2705}',
                  description:
                      'Your password has been successfully reset. If you didn\'t request this change, please contact support immediately.',
                  time: '20:30 PM',
                  isUnread: false,
                ),
                const SizedBox(height: 24),
                _buildNotificationItem(
                  icon: Icons.star_border,
                  title: 'Exciting New Feature \u{1F195}',
                  description:
                      'We\'ve just launched a new feature that will enhance your user experience. Check it out now!',
                  time: '16:29 PM',
                  isUnread: false,
                ),
                const SizedBox(height: 24),
                _buildNotificationItem(
                  icon: Icons.calendar_today_outlined,
                  title: 'Event Reminder \u{1F4C5}',
                  description:
                      'Don\'t forget our upcoming event next week! Mark your calendars and stay tuned for more details.',
                  time: '09:00 AM',
                  isUnread: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String description,
    required String time,
    required bool isUnread,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE5E5EA), width: 1.5),
          ),
          child: Icon(icon, color: const Color(0xFF1F1F1F), size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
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
                  if (isUnread) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4159E6),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right,
                    color: Color(0xFFA1A1A5),
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF6B7280),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                time,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFA1A1A5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
