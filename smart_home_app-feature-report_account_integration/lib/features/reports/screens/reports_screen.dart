import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/features/reports/screens/device_consumption_detail_screen.dart';
import 'package:smart_home_app/features/reports/widgets/custom_date_picker_bottom_sheet.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'Last 6 Months';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            Row(
              children: const [
                Expanded(
                  child: _ConsumptionCard(
                    title: 'This month',
                    kwh: '825.40',
                    cost: '\$123.81',
                    icon: Icons.bolt_rounded,
                    iconColor: Colors.white,
                    iconBgColor: Color(0xFFFF951C),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _ConsumptionCard(
                    title: 'Previous month',
                    kwh: '958.75',
                    cost: '\$143.81',
                    icon: Icons.power,
                    iconColor: Colors.white,
                    iconBgColor: Color(0xFF4159E6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildStatisticsCard(context),
            const SizedBox(height: 32),
            _buildDevicesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Text(
          'My Home',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 28,
          color: Color(0xFF262626),
        ),
        const Spacer(),
        IconButton(
          onPressed: () {
            showGeneralDialog(
              context: context,
              barrierDismissible: true,
              barrierLabel: 'Dismiss',
              barrierColor: Colors.black.withOpacity(0.5),
              transitionDuration: const Duration(milliseconds: 300),
              pageBuilder: (context, anim1, anim2) => const CustomDatePickerBottomSheet(),
              transitionBuilder: (context, anim1, anim2, child) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -1),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: anim1, curve: Curves.easeInOut)),
                  child: child,
                );
              },
            );
          },
          icon: const Icon(Icons.calendar_month_outlined, color: Color(0xFF191919), size: 28),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF191919), size: 28),
        ),
      ],
    );
  }

  Widget _buildStatisticsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Statistics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF191919),
                ),
              ),
              _buildPeriodDropdown(context),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 32),
          SizedBox(
            height: 230,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _ChartBar(label: 'Jul', value: 0.6, isHovered: false),
                _ChartBar(label: 'Aug', value: 0.5, isHovered: false),
                _ChartBar(label: 'Sept', value: 0.8, isHovered: false),
                _ChartBar(label: 'Oct', value: 0.55, isHovered: true, tooltipValue: '785.48'),
                _ChartBar(label: 'Nov', value: 0.9, isHovered: false),
                _ChartBar(label: 'Dec', value: 0.65, isHovered: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodDropdown(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPeriodMenu(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E5EA)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedPeriod,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF191919),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: Color(0xFF191919)),
          ],
        ),
      ),
    );
  }

  void _showPeriodMenu(BuildContext context) {
    showMenu(
      context: context,
      position: const RelativeRect.fromLTRB(100, 200, 20, 0),
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: [
        'Today',
        'This Week',
        'Last month',
        'Last 3 months',
        'Last 6 months',
        'This year',
        'Last year',
        'All time',
        'Custom range..'
      ].map((String choice) {
        return PopupMenuItem<String>(
          value: choice,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                choice,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF191919),
                ),
              ),
              if (choice != 'Custom range..')
                const Divider(color: Color(0xFFF3F4F6), height: 16),
            ],
          ),
        );
      }).toList(),
    ).then((choice) {
      if (choice != null) {
        if (choice == 'Custom range..') {
          showGeneralDialog(
            context: context,
            barrierDismissible: true,
            barrierLabel: 'Dismiss',
            barrierColor: Colors.black.withOpacity(0.5),
            transitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (context, anim1, anim2) => const CustomDatePickerBottomSheet(),
            transitionBuilder: (context, anim1, anim2, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: anim1, curve: Curves.easeInOut)),
                child: child,
              );
            },
          );
        } else {
          setState(() {
            _selectedPeriod = choice;
          });
        }
      }
    });
  }

  Widget _buildDevicesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Devices',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF191919),
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF191919)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<List<DeviceModel>>(
          valueListenable: DeviceRepository.instance.devicesNotifier,
          builder: (context, devices, _) {
            // Group devices by name
            final Map<String, List<DeviceModel>> groupedDevices = {};
            for (var device in devices) {
              if (!groupedDevices.containsKey(device.name)) {
                groupedDevices[device.name] = [];
              }
              groupedDevices[device.name]!.add(device);
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.65,
              ),
              itemCount: groupedDevices.keys.length,
              itemBuilder: (context, index) {
                final groupName = groupedDevices.keys.elementAt(index);
                final groupDevices = groupedDevices[groupName]!;
                final imagePath = groupDevices.first.imagePath;

                // Mocks for UI matching if kwh is not fully populated
                final totalKwh = (184.69 - index * 60).abs();
                final cost = totalKwh * 0.15; // Example 15 cents per kwh

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DeviceConsumptionDetailScreen(
                          deviceName: groupName,
                          devices: groupDevices,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              imagePath.isEmpty ? 'lib/shared/image/den.png' : imagePath,
                              height: 44,
                              width: 44,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: totalKwh.toStringAsFixed(2),
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF191919),
                                          ),
                                        ),
                                        const TextSpan(
                                          text: ' kWh',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${cost.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    groupName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF191919),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${groupDevices.length} devices',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 6),
                              child: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF191919)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _ConsumptionCard extends StatelessWidget {
  final String title;
  final String kwh;
  final String cost;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;

  const _ConsumptionCard({
    required this.title,
    required this.kwh,
    required this.cost,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: kwh,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF191919),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const TextSpan(
                        text: ' kWh',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  cost,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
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

class _ChartBar extends StatelessWidget {
  final String label;
  final double value; // 0.0 to 1.0 (relative height)
  final bool isHovered;
  final String? tooltipValue;

  const _ChartBar({
    required this.label,
    required this.value,
    this.isHovered = false,
    this.tooltipValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isHovered && tooltipValue != null)
          Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF4159E6), width: 3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tooltipValue!,
                      style: const TextStyle(
                        color: Color(0xFF191919),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Text(
                      'kWh',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -1),
                child: CustomPaint(
                  size: const Size(12, 6),
                  painter: _TooltipTrianglePainter(),
                ),
              ),
              const SizedBox(height: 2),
            ],
          )
        else
          const SizedBox(height: 52),
        Container(
          width: 44,
          height: 140 * value,
          decoration: BoxDecoration(
            color: isHovered ? const Color(0xFF4159E6) : const Color(0xFF8699FF),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}

class _TooltipTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4159E6)
      ..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width / 2, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
