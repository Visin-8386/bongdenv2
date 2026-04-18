import 'package:flutter/material.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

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
          'Contact Support',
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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            _buildContactCard(
              title: 'Customer Support',
              icon: Icons.headset_mic_rounded,
              iconColor: const Color(0xFF4159E6),
            ),
            const SizedBox(height: 16),
            _buildContactCard(
              title: 'Website',
              icon: Icons.language_rounded,
              iconColor: const Color(0xFF4159E6),
            ),
            const SizedBox(height: 16),
            _buildContactCard(
              title: 'WhatsApp',
              icon: Icons.chat_bubble_outline_rounded, // Use generic as WhatsApp is missing
              iconColor: const Color(0xFF4159E6),
            ),
            const SizedBox(height: 16),
            _buildContactCard(
              title: 'Facebook',
              icon: Icons.facebook_rounded,
              iconColor: const Color(0xFF4159E6),
            ),
            const SizedBox(height: 16),
            _buildContactCard(
              title: 'Twitter',
              icon: Icons.chat_rounded, // generic as Twitter is missing
              iconColor: const Color(0xFF4159E6),
            ),
            const SizedBox(height: 16),
            _buildContactCard(
              title: 'Instagram',
              icon: Icons.camera_alt_rounded, // generic
              iconColor: const Color(0xFF4159E6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required String title,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          Icon(
            icon,
            color: iconColor,
            size: 24,
          ),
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
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 18,
            color: Color(0xFF191919),
          ),
        ],
      ),
    );
  }
}
