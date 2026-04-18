import 'package:flutter/material.dart';

class AdditionalSettingsScreen extends StatelessWidget {
  const AdditionalSettingsScreen({super.key});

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
          'Additional Settings',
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
            _buildSettingItem(title: 'Temperature Units', value: 'Celsius'),
            _buildSettingItem(title: 'Clear Cache', value: '15.6 MB'),
            _buildSettingItem(title: 'Experimental Features'),
            _buildSettingItem(title: 'System Permissions'),
            _buildSettingItem(title: 'Legal Information'),
            _buildSettingItem(title: 'Check for Updates'),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({required String title, String? value}) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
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
            if (value != null) ...[
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF191919),
                ),
              ),
              const SizedBox(width: 8),
            ],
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
