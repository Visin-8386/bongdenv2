import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';

class CameraControl extends StatefulWidget {
  final DeviceModel device;
  const CameraControl({super.key, required this.device});

  @override
  State<CameraControl> createState() => _CameraControlState();
}

class _CameraControlState extends State<CameraControl> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildVideoFeed(),
        const Spacer(),
        _buildGrid(),
        const Spacer(),
        _buildBottomControls(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildVideoFeed() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.black,
            image: const DecorationImage(
              image: AssetImage('figma/50_Light_control device - smart v1 cctv.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: Color(0xFFFF4949), shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      const Text('Live', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.zoom_in, color: Colors.white),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_up, color: Colors.white),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.fullscreen, color: Colors.white),
                      onPressed: () {},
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

  Widget _buildGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 32,
        crossAxisSpacing: 16,
        children: [
          _buildActionItem(Icons.play_circle_outline, 'Playback'),
          _buildActionItem(Icons.camera_alt_outlined, 'Snapshot'),
          _buildActionItem(Icons.mic_none_outlined, 'Speak'),
          _buildActionItem(Icons.videocam_outlined, 'Record'),
          _buildActionItem(Icons.photo_library_outlined, 'Gallery'),
          _buildActionItem(Icons.lock_outline, 'Private Mo..'),
          _buildActionItem(Icons.nightlight_outlined, 'Night Mode'),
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
        Icon(icon, color: const Color(0xFF191919), size: 28),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF191919), size: 24),
        ),
        const SizedBox(width: 32),
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: Color(0xFF4159E6),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x334159E6),
                blurRadius: 16,
                offset: Offset(0, 8),
              )
            ],
          ),
          child: const Icon(Icons.pause_rounded, color: Colors.white, size: 32),
        ),
        const SizedBox(width: 32),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF191919), size: 24),
        ),
      ],
    );
  }
}
