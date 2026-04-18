import 'package:flutter/material.dart';
import 'package:smart_home_app/features/account_settings/home_management/screens/home_detail_screen.dart';

import 'package:smart_home_app/features/account_settings/home_management/screens/create_home_screen.dart';
import 'package:smart_home_app/features/account_settings/home_management/screens/join_home_scan_screen.dart';

class HomeManagementScreen extends StatefulWidget {
  const HomeManagementScreen({super.key});

  @override
  State<HomeManagementScreen> createState() => _HomeManagementScreenState();
}

class _HomeManagementScreenState extends State<HomeManagementScreen> {
  final List<String> _homes = [
    'My Home',
    'My Apartment',
    'My Office',
    "My Parents' House",
    'My Garden',
  ];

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
          'Home Management',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF191919)),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: _homes.asMap().entries.map((entry) {
                        final i = entry.key;
                        final homeName = entry.value;
                        return Column(
                          children: [
                            _buildHomeItem(context, homeName),
                            if (i < _homes.length - 1)
                              const Divider(height: 1, color: Color(0xFFF3F4F6), indent: 20, endIndent: 20),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      final newHome = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CreateHomeScreen()),
                      );
                      if (newHome != null && newHome is String && newHome.isNotEmpty) {
                        setState(() {
                          _homes.add(newHome);
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4159E6),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: const Text(
                      'Create a Home',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () async {
                      final joinedHome = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const JoinHomeScanScreen()),
                      );
                      if (joinedHome != null && joinedHome is String && joinedHome.isNotEmpty) {
                        setState(() {
                          _homes.add(joinedHome);
                        });
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF4159E6),
                      side: const BorderSide(color: Color(0xFF4159E6), width: 1.5),
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: const Text(
                      'Join a Home',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeItem(BuildContext context, String title) {
    return InkWell(
      onTap: () {
        if (title == 'My Home') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HomeDetailScreen()),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF191919),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0xFF191919)),
          ],
        ),
      ),
    );
  }
}
