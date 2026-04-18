import 'package:flutter/material.dart';

class LinkedAccountsScreen extends StatefulWidget {
  const LinkedAccountsScreen({super.key});

  @override
  State<LinkedAccountsScreen> createState() => _LinkedAccountsScreenState();
}

class _LinkedAccountsScreenState extends State<LinkedAccountsScreen> {
  final Map<String, bool> _accounts = {
    'Google': true,
    'Apple': true,
    'Facebook': false,
    'Twitter': false,
  };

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
          'Linked Accounts',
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
            _buildAccountCard(
              name: 'Google',
              isConnected: _accounts['Google']!,
              iconWidget: const Icon(Icons.g_mobiledata_rounded, color: Colors.white, size: 36),
              iconColor: const Color(0xFFEA4335), // Google placeholder color
            ),
            const SizedBox(height: 16),
            _buildAccountCard(
              name: 'Apple',
              isConnected: _accounts['Apple']!,
              iconWidget: const Icon(Icons.apple_rounded, color: Colors.white, size: 28),
              iconColor: Colors.black,
            ),
            const SizedBox(height: 16),
            _buildAccountCard(
              name: 'Facebook',
              isConnected: _accounts['Facebook']!,
              iconWidget: const Icon(Icons.facebook_rounded, color: Colors.white, size: 28),
              iconColor: const Color(0xFF1877F2),
            ),
            const SizedBox(height: 16),
            _buildAccountCard(
              name: 'Twitter',
              isConnected: _accounts['Twitter']!,
              // Simple text placeholder for twitter logo
              iconWidget: const Center(child: Text('X', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
              iconColor: const Color(0xFF1DA1F2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard({
    required String name,
    required bool isConnected,
    required Widget iconWidget,
    required Color iconColor,
  }) {
    return Container(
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
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor,
              shape: BoxShape.circle,
            ),
            child: Center(child: iconWidget),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF191919),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _accounts[name] = !isConnected;
              });
            },
            child: Text(
              isConnected ? 'Connected' : 'Connect',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isConnected ? const Color(0xFF6B7280) : const Color(0xFF4159E6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
