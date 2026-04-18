import 'package:flutter/material.dart';
import 'package:smart_home_app/features/account_settings/help_support/screens/contact_support_screen.dart';
import 'package:smart_home_app/features/account_settings/help_support/screens/faq_screen.dart';
import 'package:smart_home_app/features/account_settings/help_support/screens/privacy_policy_screen.dart';
import 'package:smart_home_app/features/account_settings/help_support/screens/terms_of_service_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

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
          'Help & Support',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            _buildActionTile(
              context,
              title: 'FAQ',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const FaqScreen()));
              },
            ),
            _buildActionTile(
              context,
              title: 'Contact Support',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactSupportScreen()));
              },
            ),
            _buildActionTile(
              context,
              title: 'Privacy Policy',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
              },
            ),
            _buildActionTile(
              context,
              title: 'Terms of Service',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()));
              },
            ),
            _buildActionTile(context, title: 'Partner', onTap: () {}),
            _buildActionTile(context, title: 'Job Vacancy', onTap: () {}),
            _buildActionTile(context, title: 'Accessibility', onTap: () {}),
            _buildActionTile(context, title: 'Feedback', onTap: () {}),
            _buildActionTile(context, title: 'About us', onTap: () {}),
            _buildActionTile(context, title: 'Rate us', onTap: () {}),
            _buildActionTile(context, title: 'Visit Our Website', onTap: () {}),
            _buildActionTile(context, title: 'Follow us on Social Media', onTap: () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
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
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18,
              color: Color(0xFF191919),
            ),
          ],
        ),
      ),
    );
  }
}
