import 'package:flutter/material.dart';
import 'package:smart_home_app/features/account_settings/voice_assistants/screens/assistant_link_screen.dart';

class VoiceAssistantsScreen extends StatelessWidget {
  const VoiceAssistantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Assistants'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _assistantTile(
            context,
            name: 'Google Assistant',
            subtitle: 'Link to control devices with voice commands.',
          ),
          const SizedBox(height: 12),
          _assistantTile(
            context,
            name: 'Amazon Alexa',
            subtitle: 'Link Alexa routines to your smart home.',
          ),
        ],
      ),
    );
  }

  Widget _assistantTile(
    BuildContext context, {
    required String name,
    required String subtitle,
  }) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: Colors.white,
      leading: const Icon(Icons.record_voice_over_rounded),
      title: Text(name),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AssistantLinkScreen(assistantName: name),
          ),
        );
      },
    );
  }
}
