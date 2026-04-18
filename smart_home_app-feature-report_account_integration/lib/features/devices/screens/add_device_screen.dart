import 'package:flutter/material.dart';
import 'package:smart_home_app/features/devices/screens/device_connect_screen.dart';
import 'package:smart_home_app/features/devices/screens/scan_device_screen.dart';

class AddDeviceScreen extends StatefulWidget {
  const AddDeviceScreen({super.key});

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen>
    with SingleTickerProviderStateMixin {
  int _tabIndex = 0;
  int _selectedCategoryIndex = 0; // State for filter categories
  late AnimationController _animationController;

  final List<String> _categories = [
    'Popular',
    'Lightning',
    'Camera',
    'Electrical',
  ];

  final List<Map<String, String>> _manualDevices = [
    {
      'name': 'Smart V1 CCTV',
      'image': 'lib/shared/image/image.png',
      'category': 'Camera',
    },
    {
      'name': 'Modem WiFi TpLink',
      'image': 'lib/shared/image/modem_wifi.png',
      'category': 'Electrical',
    },
    {
      'name': 'Smart V2 CCTV',
      'image': 'lib/shared/image/image.png',
      'category': 'Camera',
    },
    {
      'name': 'Smart Lamp',
      'image': 'lib/shared/image/den.png',
      'category': 'Lightning',
    },
    {
      'name': 'Smart Speaker',
      'image': 'lib/shared/image/loa.png',
      'category': 'Electrical',
    },
    {
      'name': 'Air Conditioner',
      'image': 'lib/shared/image/may_lanh.png',
      'category': 'Electrical',
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startConnecting() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ScanDeviceScreen(),
      ),
    );
  }

  String _normalizeRepositoryCategory(String uiCategory) {
    switch (uiCategory) {
      case 'Camera':
        return 'Cameras';
      default:
        return uiCategory;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Add Device',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.crop_free_rounded,
              color: Color(0xFF191919),
              size: 28,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanDeviceScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              _buildSegmentedControl(),
              if (_tabIndex == 0) ...[
                const SizedBox(height: 24),
                _buildStatusPill(),
              ],
              const SizedBox(height: 24),
              Expanded(child: _buildMainContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    if (_tabIndex == 1) {
      return _buildAddManualView();
    }

    return _buildScanningView();
  }

  Widget _buildSegmentedControl() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            left: _tabIndex == 0
                ? 4
                : (MediaQuery.of(context).size.width - 48 - 8) / 2 + 4,
            top: 4,
            bottom: 4,
            width: (MediaQuery.of(context).size.width - 48 - 8) / 2,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF3F54DE),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3F54DE).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _tabIndex = 0),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Text(
                      'Nearby Devices',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: _tabIndex == 0
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: _tabIndex == 0
                            ? Colors.white
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _tabIndex = 1),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Text(
                      'Add Manual',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: _tabIndex == 1
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: _tabIndex == 1
                            ? Colors.white
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5F7),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSmallIcon(Icons.wifi),
          const SizedBox(width: 8),
          _buildSmallIcon(Icons.bluetooth),
          const SizedBox(width: 12),
          const Text(
            'Turn on your Wifi & Bluetooth to connect',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 12, color: const Color(0xFF3F54DE)),
    );
  }

  Widget _buildAddManualView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final isSelected = _selectedCategoryIndex == index;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategoryIndex = index;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF3F54DE)
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF3F54DE)
                          : const Color(0xFFE5E7EB),
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      _categories[index],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF191919),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Builder(
            builder: (context) {
              final currentCategory = _categories[_selectedCategoryIndex];
              final filteredDevices = currentCategory == 'Popular'
                  ? _manualDevices
                  : _manualDevices
                        .where((d) => d['category'] == currentCategory)
                        .toList();

              return GridView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                  childAspectRatio: 0.85,
                ),
                itemCount: filteredDevices.length,
                itemBuilder: (context, index) {
                  final device = filteredDevices[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeviceConnectScreen(
                            deviceName: device['name']!,
                            deviceImage: device['image']!,
                            deviceCategory: _normalizeRepositoryCategory(
                              device['category'] ?? 'Electrical',
                            ),
                          ),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFAFA),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: Image.asset(
                                device['image']!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          device['name']!,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF191919),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildScanningView() {
    return Column(
      children: [
        const Text(
          'Looking for nearby devices...',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
          ),
        ),
        const Spacer(),
        // Radar Animation
        SizedBox(
          width: 240,
          height: 240,
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  _buildRadarCircle(1.0, 0.1),
                  _buildRadarCircle(0.75, 0.2),
                  _buildRadarCircle(0.5, 0.4),
                  // Center Avatar
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const ClipOval(
                      child: Icon(
                        Icons.person_rounded,
                        size: 40,
                        color: Color(0xFFD1D5DB),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _startConnecting,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F54DE),
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: const Text(
              'Scan QR to Provision',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Can't find your devices? ",
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            GestureDetector(
              onTap: () {},
              child: const Text(
                'Learn more',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF3F54DE),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRadarCircle(double scaleOffset, double opacity) {
    double progress = _animationController.value;
    double scale = (progress + scaleOffset) % 1.0;
    double currentOpacity = opacity * (1.0 - scale);

    return Transform.scale(
      scale: 0.5 + (scale * 2.5),
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF3F54DE).withOpacity(currentOpacity),
            width: 2,
          ),
        ),
      ),
    );
  }

}
