import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/features/devices/widgets/arc_slider.dart';

class SpeakerControl extends StatefulWidget {
  final DeviceModel device;
  const SpeakerControl({super.key, required this.device});

  @override
  State<SpeakerControl> createState() => _SpeakerControlState();
}

class _SpeakerControlState extends State<SpeakerControl> {
  double _volume = 0.65;
  bool _isPlaying = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildNowPlaying(),
        const Spacer(),
        Expanded(
          flex: 4,
          child: Center(
            child: ArcSlider(
              value: _volume,
              onChanged: (val) => setState(() => _volume = val),
              thumbColor: Colors.white,
              colors: const [Color(0xFF3F54DE), Color(0xFF5A72F8)],
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(_volume * 100).toInt()}%',
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w700, color: Color(0xFF191919)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Volume',
                    style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Spacer(),
        _buildPlaybackControls(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildNowPlaying() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.music_note, color: Color(0xFF1DB954), size: 20),
          const SizedBox(width: 8),
          const Text(
            'Ed Sheeran - Shape of You',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF191919)),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.skip_previous_rounded, size: 36, color: Color(0xFF4159E6)),
              ),
              const SizedBox(width: 24),
              GestureDetector(
                onTap: () => setState(() => _isPlaying = !_isPlaying),
                child: Container(
                  width: 72,
                  height: 72,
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
                  child: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.skip_next_rounded, size: 36, color: Color(0xFF4159E6)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              const Text('02:48', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: 0.65,
                    backgroundColor: const Color(0xFFE5E7EB),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4159E6)),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text('03:53', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
            ],
          ),
        ],
      ),
    );
  }
}
