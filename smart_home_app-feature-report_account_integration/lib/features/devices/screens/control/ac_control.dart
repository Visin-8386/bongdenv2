import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/features/devices/widgets/arc_slider.dart';

class ACControl extends StatefulWidget {
  final DeviceModel device;
  const ACControl({super.key, required this.device});

  @override
  State<ACControl> createState() => _ACControlState();
}

class _ACControlState extends State<ACControl> {
  int _selectedTab = 0; // 0: Cooling, 1: Heating, 2: Purifying
  double _tempVal = 0.5;

  @override
  Widget build(BuildContext context) {
    int tempC = 16 + (_tempVal * 14).round(); 
    return Column(
      children: [
        _buildTabs(),
        const SizedBox(height: 32),
        Expanded(
          child: Center(
            child: ArcSlider(
              value: _tempVal,
              onChanged: (val) => setState(() => _tempVal = val),
              thumbColor: Colors.white,
              colors: const [Color(0xFF3F54DE), Color(0xFF5A72F8)],
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$tempC°c',
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w700, color: Color(0xFF191919)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Temperature',
                    style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
          ),
        ),
        _buildGrid(),
        const SizedBox(height: 24),
        _buildScheduleButton(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildTabItem('Cooling', 0),
          _buildTabItem('Heating', 1),
          _buildTabItem('Purifying', 2),
        ],
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    bool selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF4159E6) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              )
            ] : null,
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : const Color(0xFF6B7280),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 24,
        crossAxisSpacing: 16,
        children: [
          _buildActionItem(Icons.ac_unit, 'Mode'),
          _buildActionItem(Icons.air, 'Wind Speed'),
          _buildActionItem(Icons.compare_arrows, 'Wind Direct..'),
          _buildActionItem(Icons.add_road, 'Precision Ai..'),
          _buildActionItem(Icons.nature, 'Eco'),
          _buildActionItem(Icons.nights_stay, 'Sleep'),
          _buildActionItem(Icons.timer_outlined, 'Timer'),
          _buildActionItem(Icons.grid_view_rounded, 'More'),
        ],
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: const Color(0xFF6B7280), size: 28),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildScheduleButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF0F2FF),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          ),
          child: const Text(
            'Schedule Automatic ON/OFF & Smart Scene',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF4159E6)),
          ),
        ),
      ),
    );
  }
}
