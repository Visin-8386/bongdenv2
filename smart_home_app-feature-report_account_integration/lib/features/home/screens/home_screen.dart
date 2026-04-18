import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/core/repositories/simple_device_repository.dart';
import 'package:smart_home_app/features/devices/screens/category_detail_screen.dart';
import 'package:smart_home_app/features/devices/screens/scan_device_screen.dart';
import 'package:smart_home_app/features/devices/widgets/smart_device_card.dart';

import '../../account_settings/screens/account_screen.dart';
import '../../devices/screens/add_device_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../smart/screens/create_scene_screen.dart';
import '../../smart/screens/smart_screens.dart';
import 'chat_screen.dart';
import 'notification_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.initialBottomNav = 0, this.initialSmartTab = 0});

  final int initialBottomNav;
  final int initialSmartTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedBottomNav;
  String _selectedRoom = 'Living Room';
  bool _isFabMenuOpen = false;

  final List<String> _rooms = [
    'All Rooms',
    'Living Room',
    'Bedroom',
    'Kitchen',
  ];

  @override
  void initState() {
    super.initState();
    _selectedBottomNav = widget.initialBottomNav;
    // Keep both repositories in sync until the app finishes migrating to one source of truth.
    SimpleDeviceRepository.instance.loadDevices();
    DeviceRepository.instance.loadAllDevices();
  }

  @override
  void dispose() {
      super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget scaffold = Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      body: IndexedStack(
        index: _selectedBottomNav,
        children: [
          _buildHomeTab(),
          SmartScreen(initialTab: widget.initialSmartTab),
          const ReportsScreen(),
          const AccountScreen(),
        ],
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedBottomNav,
            onTap: (index) {
              setState(() {
                _selectedBottomNav = index;
                _isFabMenuOpen = false;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0,
            selectedItemColor: const Color(0xFF3F57E8),
            unselectedItemColor: const Color(0xFF9CA3AF),
            selectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
            items: [
              BottomNavigationBarItem(
                icon: const SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Icon(Icons.home_outlined, size: 30, color: Color(0xFF9CA3AF)),
                  ),
                ),
                activeIcon: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3F57E8),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: const Center(
                        child: Icon(Icons.home_rounded, size: 22, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF9CA3AF), width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Icon(Icons.check, size: 16, color: Color(0xFF9CA3AF)),
                      ),
                    ),
                  ),
                ),
                activeIcon: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3F57E8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Icon(Icons.check, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                label: 'Smart',
              ),
              BottomNavigationBarItem(
                icon: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF9CA3AF), width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Icon(Icons.analytics_outlined, size: 16, color: Color(0xFF9CA3AF)),
                          ),
                        ),
                        Positioned(
                          top: -1,
                          right: -1,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: const Color(0xFF9CA3AF),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                activeIcon: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3F57E8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Icon(Icons.analytics_outlined, size: 16, color: Colors.white),
                          ),
                        ),
                        Positioned(
                          top: -1,
                          right: -1,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                label: 'Reports',
              ),
              const BottomNavigationBarItem(
                icon: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Icon(Icons.person_outline_rounded, size: 28, color: Color(0xFF9CA3AF)),
                  ),
                ),
                activeIcon: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(
                    child: Icon(Icons.person_rounded, size: 28, color: Color(0xFF3F57E8)),
                  ),
                ),
                label: 'Account',
              ),
            ],
          ),
        ),
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          scaffold,
          if (_selectedBottomNav == 0 && _isFabMenuOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isFabMenuOpen = false;
                  });
                },
                child: Container(
                  color: const Color(0xFF0F172A).withOpacity(0.6),
                ),
              ),
            ),
          if (_selectedBottomNav == 0 || _selectedBottomNav == 1)
            Positioned(
              bottom: kBottomNavigationBarHeight + MediaQuery.paddingOf(context).bottom + 32,
            right: 24,
            child: _selectedBottomNav == 1
                ? SizedBox(
                    width: 60,
                    height: 60,
                    child: FloatingActionButton(
                      heroTag: 'smart_add_fab',
                      elevation: 4,
                      backgroundColor: const Color(0xFF4159E6),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CreateSceneScreen(),
                          ),
                        );
                      },
                      shape: const CircleBorder(),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: FloatingActionButton(
                          heroTag: 'voice_fab',
                          elevation: 0,
                          backgroundColor: const Color(0xFFF0F2FF),
                          onPressed: () {},
                          shape: const CircleBorder(),
                          child: Icon(
                            Icons.mic_none_rounded,
                            color: _isFabMenuOpen
                                ? const Color(0xFF4159E6).withOpacity(0.3)
                                : const Color(0xFF4159E6),
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 60,
                        height: 60,
                        child: FloatingActionButton(
                          heroTag: 'add_fab',
                          elevation: _isFabMenuOpen ? 0 : 4,
                          backgroundColor: const Color(0xFF4159E6),
                          onPressed: () {
                            setState(() {
                              _isFabMenuOpen = !_isFabMenuOpen;
                            });
                          },
                          shape: const CircleBorder(),
                          child: AnimatedRotation(
                            turns: _isFabMenuOpen ? 0.125 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),

          if (_selectedBottomNav == 0 && _isFabMenuOpen)
            Positioned(
              bottom:
                  kBottomNavigationBarHeight +
                  MediaQuery.paddingOf(context).bottom +
                  32 +
                  60 +
                  8,
              right: 24,
              child: _buildFabMenuBubble(context),
            ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          const _WeatherCard(),
          const SizedBox(height: 24),
          _buildCategoryCards(),
          const SizedBox(height: 28),
          _buildAllDevicesHeader(),
          const SizedBox(height: 16),
          _buildRoomFilter(),
          const SizedBox(height: 24),
            ValueListenableBuilder<List<SimpleDeviceModel>>(
              valueListenable: SimpleDeviceRepository.instance.devicesNotifier,
            builder: (context, devices, _) {
              if (devices.isEmpty) {
                return Column(
                  children: [
                    const _NoDevicesPlaceholder(),
                    const SizedBox(height: 32),
                    Center(
                      child: SizedBox(
                        width: 200,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddDeviceScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: const Color(0xFF4159E6),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, size: 22),
                              SizedBox(width: 8),
                              Text(
                                'Add Device',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              final filteredDevices = _selectedRoom == 'All Rooms'
                  ? devices
                  : devices.where((d) => d.room == _selectedRoom).toList();

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                itemCount: filteredDevices.length,
                itemBuilder: (context, index) {
                  final device = filteredDevices[index];
                  return SmartDeviceCard(device: device);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFabMenuBubble(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.white,
          elevation: 4,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 180,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_selectedBottomNav == 1) ...[
                  _buildMenuItem(
                    icon: Icons.add_task_rounded,
                    label: 'Create Scene',
                    onTap: () {
                      setState(() => _isFabMenuOpen = false);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreateSceneScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF3F4F6),
                  ),
                ],
                _buildMenuItem(
                  icon: Icons.business_center_outlined,
                  label: 'Add Device',
                  onTap: () {
                    setState(() => _isFabMenuOpen = false);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddDeviceScreen(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF3F4F6),
                ),
                _buildMenuItem(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Scan',
                  onTap: () {
                    setState(() => _isFabMenuOpen = false);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScanDeviceScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: CustomPaint(
            size: const Size(20, 12),
            painter: _TrianglePainter(),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF191919), size: 24),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF191919),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildHeader() {
    return Row(
      children: [
        PopupMenuButton<String>(
          offset: const Offset(0, 40),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
          elevation: 4,
          onSelected: (value) {
            // Handle selection if needed
          },
          itemBuilder: (context) => [
            _buildPopupMenuItem('My Home', isSelected: true),
            _buildPopupMenuItem('My Apartment'),
            _buildPopupMenuItem('My Office'),
            _buildPopupMenuItem('My Parents\' House'),
            _buildPopupMenuItem('My Garden'),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: 'Home Management',
              child: Row(
                children: const [
                  Icon(
                    Icons.settings_outlined,
                    color: Color(0xFF191919),
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Home Management',
                    style: TextStyle(
                      color: Color(0xFF191919),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
          child: Row(
            children: const [
              Text(
                'My Home',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191919),
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 28,
                color: Color(0xFF262626),
              ),
            ],
          ),
        ),
        const Spacer(),
        // Robot Avatar
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChatScreen()),
            );
          },
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE5E5EA), width: 1.5),
            ),
            child: const Icon(
              Icons.smart_toy_outlined, // Fallback for the robot avatar
              color: Color(0xFF0F172A),
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Notification Bell
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationScreen()),
            );
          },
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF5F5F7),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xFF1F1F1F),
                  size: 26,
                ),
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF5A58),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF5F5F7),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(
    String title, {
    bool isSelected = false,
  }) {
    return PopupMenuItem<String>(
      value: title,
      child: Row(
        children: [
          if (isSelected)
            const Icon(Icons.check, color: Color(0xFF4159E6), size: 20)
          else
            const SizedBox(width: 20),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: const Color(0xFF191919),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllDevicesHeader() {
    return Row(
      children: [
        const Text(
          'All Devices',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1B1B1D),
          ),
        ),
        const Spacer(),
        const Icon(Icons.more_vert_rounded, size: 26, color: Color(0xFF1B1B1D)),
      ],
    );
  }

  Widget _buildRoomFilter() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _rooms.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final room = _rooms[index];
          final selected = room == _selectedRoom;

          return ValueListenableBuilder<List<DeviceModel>>(
            valueListenable: DeviceRepository.instance.devicesNotifier,
            builder: (context, devices, _) {
              final count = room == 'All Rooms'
                  ? devices.length
                  : devices.where((d) => d.room == room).length;
              final roomText = '$room ($count)';

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedRoom = room;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF4159E6)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFF4159E6)
                          : const Color(0xFFE5E5EA),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    roomText,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? Colors.white : const Color(0xFF1C1C1E),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCategoryCards() {
    return ValueListenableBuilder<List<DeviceModel>>(
      valueListenable: DeviceRepository.instance.devicesNotifier,
      builder: (context, devices, _) {
        final lightningCount = devices
            .where((d) => d.category == 'Lightning')
            .length;
        final camerasCount = devices
            .where((d) => d.category == 'Cameras')
            .length;
        final electricalCount = devices
            .where((d) => d.category == 'Electrical')
            .length;

        return SizedBox(
          height: 120, // Adjusted height for horizontal cards
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              _CategoryCard(
                title: 'Lightning',
                subtitle: '$lightningCount lights',
                icon: Icons.lightbulb_outline,
                iconColor: const Color(0xFFE28C3C),
                backgroundColor: const Color(0xFFFCF6ED),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const CategoryDetailScreen(categoryName: 'Lightning'),
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              _CategoryCard(
                title: 'Cameras',
                subtitle: '$camerasCount cameras',
                icon: Icons.videocam_outlined,
                iconColor: const Color(0xFFB14EE6),
                backgroundColor: const Color(0xFFF3EDF9),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const CategoryDetailScreen(categoryName: 'Cameras'),
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              _CategoryCard(
                title: 'Electrical',
                subtitle: '$electricalCount devices',
                icon: Icons.power_outlined,
                iconColor: const Color(0xFFF05141),
                backgroundColor: const Color(0xFFFCEEED),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CategoryDetailScreen(
                        categoryName: 'Electrical',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140, // Match typical card width
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 32),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF191919),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5A72F8), Color(0xFF3F54DE)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4159E6).withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.15,
              child: CustomPaint(painter: _WeatherPatternPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: '20',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 48,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                            ),
                            TextSpan(
                              text: ' °C',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'New York City, USA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Today Cloudy',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const Spacer(),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              _WeatherMeta(
                                icon: Icons.eco_outlined,
                                text: 'AQI 92',
                              ),
                              SizedBox(width: 8),
                              _WeatherMeta(
                                icon: Icons.water_drop_outlined,
                                text: '78.2%',
                              ),
                              SizedBox(width: 8),
                              _WeatherMeta(icon: Icons.air, text: '2.0 m/s'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const _SunCloudIllustration(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SunCloudIllustration extends StatelessWidget {
  const _SunCloudIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Sun
          Positioned(
            top: 5,
            right: 15,
            child: Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFDD00), Color(0xFFFF9900)],
                ),
              ),
            ),
          ),
          // Cloud
          Positioned(
            bottom: 25,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Cloud base
                Container(
                  width: 120,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                // Puffs
                Positioned(
                  bottom: 20,
                  left: 20,
                  child: Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 15,
                  right: 25,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherMeta extends StatelessWidget {
  const _WeatherMeta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.9), size: 12),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _WeatherPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final p1 = Path()
      ..moveTo(size.width * 0.04, size.height * 0.52)
      ..lineTo(size.width * 0.30, size.height * 0.28)
      ..lineTo(size.width * 0.42, size.height * 0.40)
      ..lineTo(size.width * 0.16, size.height * 0.66)
      ..close();
    final p2 = Path()
      ..moveTo(size.width * 0.58, size.height * 0.22)
      ..lineTo(size.width * 0.77, size.height * 0.05)
      ..lineTo(size.width * 0.90, size.height * 0.19)
      ..lineTo(size.width * 0.70, size.height * 0.36)
      ..close();
    final p3 = Path()
      ..moveTo(size.width * 0.67, size.height * 0.82)
      ..lineTo(size.width * 0.82, size.height * 0.68)
      ..lineTo(size.width * 0.94, size.height * 0.80)
      ..lineTo(size.width * 0.79, size.height * 0.95)
      ..close();

    canvas.drawPath(p1, paint);
    canvas.drawPath(p2, paint);
    canvas.drawPath(p3, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NoDevicesPlaceholder extends StatelessWidget {
  const _NoDevicesPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        const _ClipboardIllustration(),
        const SizedBox(height: 32),
        const Text(
          'No Devices',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E1F23),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'You haven\'t added a device yet.',
          style: TextStyle(
            fontSize: 15,
            color: const Color(0xFF6B7280),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _ClipboardIllustration extends StatelessWidget {
  const _ClipboardIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _clipboard(-0.25, -20, 5, true),
          _clipboard(0, 15, -5, false),
        ],
      ),
    );
  }

  Widget _clipboard(double rot, double dx, double dy, bool isBack) {
    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.rotate(
        angle: rot,
        child: Container(
          width: 80,
          height: 104,
          decoration: BoxDecoration(
            color: isBack ? const Color(0xFFF9FAFB) : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
            boxShadow: isBack
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -8,
                child: Column(
                  children: [
                    Container(
                      width: 10,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        border: Border.all(
                          color: const Color(0xFF4159E6),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4159E6),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()..color = Colors.white;
    var path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
