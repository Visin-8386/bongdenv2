import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/simple_device_repository.dart';
import 'package:smart_home_app/features/devices/widgets/smart_device_card.dart';

class CategoryDetailScreen extends StatelessWidget {
  final String categoryName;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
  });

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
        title: ValueListenableBuilder<List<SimpleDeviceModel>>(
          valueListenable: SimpleDeviceRepository.instance.devicesNotifier,
          builder: (context, devices, _) {
            final count = devices.where((d) => d.category == categoryName).length;
            return Text(
              '$categoryName ($count)',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF191919),
              ),
            );
          },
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
        child: ValueListenableBuilder<List<SimpleDeviceModel>>(
          valueListenable: SimpleDeviceRepository.instance.devicesNotifier,
          builder: (context, devices, _) {
            final categoryDevices = devices.where((d) => d.category == categoryName).toList();
            
            if (categoryDevices.isEmpty) {
              return const Center(child: Text('No devices in this category.'));
            }

            return GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemCount: categoryDevices.length,
              itemBuilder: (context, index) {
                final device = categoryDevices[index];
                return SmartDeviceCard(device: device, showRoom: true);
              },
            );
          },
        ),
      ),
    );
  }
}
