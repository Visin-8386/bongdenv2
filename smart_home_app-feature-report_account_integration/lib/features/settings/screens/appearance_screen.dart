import 'package:flutter/material.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'App Theme',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.light_mode_outlined),
              title: Text('Light mode'),
              subtitle: Text('Current project is designed for light mode only'),
              trailing: Icon(Icons.check_circle),
            ),
          ),
        ],
      ),
    );
  }
}
