import 'package:flutter/material.dart';
import 'package:smart_home_app/features/account_settings/help_support/screens/help_support_screen.dart';
import 'package:smart_home_app/features/account_settings/home_management/screens/home_management_screen.dart';
import 'package:smart_home_app/features/account_settings/settings_serveral/screens/account_security_screen.dart';
import 'package:smart_home_app/features/account_settings/settings_serveral/screens/additional_settings_screen.dart';
import 'package:smart_home_app/features/account_settings/settings_serveral/screens/app_appearance_screen.dart';
import 'package:smart_home_app/features/account_settings/settings_serveral/screens/data_analytics_screen.dart';
import 'package:smart_home_app/features/account_settings/settings_serveral/screens/linked_accounts_screen.dart';
import 'package:smart_home_app/features/account_settings/settings_serveral/screens/my_profile_screen.dart';
import 'package:smart_home_app/features/account_settings/settings_serveral/screens/notifications_screen.dart';
import 'package:smart_home_app/features/account_settings/voice_assistants/screens/voice_assistants_screen.dart';
import 'package:smart_home_app/features/auth/screens/sign_in_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            _buildHeader(),
            const SizedBox(height: 32),
            InkWell(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
              },
              child: _buildProfileSection(),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('General'),
            const SizedBox(height: 16),
            _buildSettingsTile(
              context,
              icon: Icons.home_outlined,
              title: 'Home Management',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeManagementScreen()),
                );
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.mic_none_rounded,
              title: 'Voice Assistants',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const VoiceAssistantsScreen()),
                );
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.gpp_good_outlined,
              title: 'Account & Security',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountSecurityScreen()));
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.swap_vert_rounded,
              title: 'Linked Accounts',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LinkedAccountsScreen()));
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.visibility_outlined,
              title: 'App Appearance',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AppAppearanceScreen()));
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.settings_outlined,
              title: 'Additional Settings',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AdditionalSettingsScreen()));
              },
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('Support'),
            const SizedBox(height: 16),
            _buildSettingsTile(
              context,
              icon: Icons.pie_chart_outline_rounded,
              title: 'Data & Analytics',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DataAnalyticsScreen()));
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.contact_support_outlined,
              title: 'Help & Support',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()));
              },
            ),
            const SizedBox(height: 16),
            _buildLogoutTile(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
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
          onPressed: () {},
          icon: const Icon(Icons.crop_free_rounded, color: Color(0xFF191919), size: 28),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF191919), size: 28),
        ),
      ],
    );
  }

  Widget _buildProfileSection() {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFE5E5EA),
            image: DecorationImage(
              // Using a placeholder avatar since actual asset is not known
              image: AssetImage('lib/shared/image/nguoi.png'), 
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Andrew Ainsley',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191919),
                ),
              ),
              SizedBox(height: 4),
              Text(
                'andrew.ainsley@yourdomain.com',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6B7280),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0xFF191919)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF8E8E93),
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Divider(color: Color(0xFFE5E5EA), height: 1),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 28, color: const Color(0xFF191919)),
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
            const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0xFF191919)),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutTile(BuildContext context) {
    return InkWell(
      onTap: () {
        _showLogoutBottomSheet(context);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: const [
            Icon(Icons.logout_rounded, size: 28, color: Color(0xFFFF3B30)),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                'Logout',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFF3B30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.only(bottom: 32, top: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E5EA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Logout',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFF3B30),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFF3F4F6), height: 1),
              const SizedBox(height: 24),
              const Text(
                'Are you sure you want to log out?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF191919),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const Divider(color: Color(0xFFF3F4F6), height: 1),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFF3F4F6),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4159E6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const SignInScreen()),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4159E6),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text(
                          'Yes, Logout',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
