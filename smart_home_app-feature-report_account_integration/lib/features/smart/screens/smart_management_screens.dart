import 'package:flutter/material.dart';

import 'smart_screens.dart';

class LogsScreen extends StatelessWidget {
  const LogsScreen({super.key});

  static const _sections = [
    _LogSection(
      day: '24',
      monthYear: 'December, 2024',
      weekday: 'Today, Sunday',
      items: [
        _LogItem(title: 'Turn on the AC', time: '09:41', succeeded: true),
        _LogItem(title: 'Welcome Home Automation', time: '09:40', succeeded: false),
        _LogItem(title: 'Quick Lights ON', time: '09:39', succeeded: true),
      ],
    ),
    _LogSection(
      day: '23',
      monthYear: 'December, 2024',
      weekday: 'Saturday',
      items: [
        _LogItem(title: 'Boost Productivity', time: '10:00', succeeded: true),
        _LogItem(title: 'Go to Office', time: '09:00', succeeded: true),
        _LogItem(title: 'Get Energized', time: '08:00', succeeded: false),
      ],
    ),
    _LogSection(
      day: '22',
      monthYear: 'December, 2024',
      weekday: 'Friday',
      items: [
        _LogItem(title: 'Outdoor Party', time: '19:30', succeeded: true),
        _LogItem(title: 'Work Mode Activate', time: '18:00', succeeded: true),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Logs',
          style: TextStyle(color: Color(0xFF191919), fontSize: 20, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined, color: Color(0xFF191919), size: 28),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          for (final section in _sections) ...[
            _LogsDateHeader(section: section),
            const SizedBox(height: 10),
            for (final item in section.items) _LogsTimelineItem(item: item),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}

class ManageSmartScenesScreen extends StatefulWidget {
  const ManageSmartScenesScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<ManageSmartScenesScreen> createState() => _ManageSmartScenesScreenState();
}

class _ManageSmartScenesScreenState extends State<ManageSmartScenesScreen> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final sceneType = _selectedTab == 0 ? 'automation' : 'tap-to-run';
    final items = SmartScreen.initialAutomations.where((scene) {
      final type = scene['type'] ?? 'automation';
      return type == sceneType;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Manage Smart Scenes',
          style: TextStyle(color: Color(0xFF191919), fontSize: 20, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF191919)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildTab('Automation', 0)),
                  Expanded(child: _buildTab('Tap-to-Run', 1)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
              itemCount: items.length,
              buildDefaultDragHandles: false,
              proxyDecorator: (child, index, animation) {
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, _) {
                    return Material(
                      color: Colors.transparent,
                      child: Transform.scale(
                        scale: 1.0,
                        child: child,
                      ),
                    );
                  },
                );
              },
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  SmartScreen.reorderScenes(
                    type: sceneType,
                    oldIndex: oldIndex,
                    newIndex: newIndex,
                  );
                });
              },
              itemBuilder: (context, index) {
                final item = items[index];
                return Padding(
                  key: ValueKey('${sceneType}_${item['title']}_$index'),
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _ManageSceneTile(
                    title: item['title'] as String,
                    index: index,
                    onDelete: () => _confirmDelete(item['title'] as String),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final selected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF3F5CFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF191919),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(String title) async {
    final shouldDelete = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _DeleteSmartSceneSheet(title: title),
    );

    if (shouldDelete == true && mounted) {
      SmartScreen.removeScene(title);
      setState(() {});
      await showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        isDismissible: true,
        builder: (_) => _DeletedSuccessSheet(title: title),
      );
    }
  }
}

class _LogsDateHeader extends StatelessWidget {
  const _LogsDateHeader({required this.section});

  final _LogSection section;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(color: Color(0xFF3F5CFF), shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            section.day,
            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      section.monthYear,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF191919)),
                    ),
                  ),
                  Text(
                    section.weekday,
                    style: const TextStyle(fontSize: 17, color: Color(0xFF6F6F74)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE9E9ED)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LogsTimelineItem extends StatelessWidget {
  const _LogsTimelineItem({required this.item});

  final _LogItem item;

  @override
  Widget build(BuildContext context) {
    final dotColor = item.succeeded ? const Color(0xFF3F5CFF) : const Color(0xFFFF5A52);
    final icon = item.succeeded ? Icons.check : Icons.priority_high;
    final status = item.succeeded ? 'Processing Succeeded' : 'Processing Failed';

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                Container(width: 1.5, height: 56, color: const Color(0xFFE2E2E7)),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF191919)),
                ),
                const SizedBox(height: 8),
                Text(
                  '${item.time} • $status',
                  style: const TextStyle(fontSize: 16, color: Color(0xFF6F6F74)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ManageSceneTile extends StatelessWidget {
  const _ManageSceneTile({required this.title, required this.index, required this.onDelete});

  final String title;
  final int index;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: const Icon(Icons.drag_indicator, color: Color(0xFF191919), size: 30),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: Color(0xFF191919)),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Color(0xFFFF5A52), size: 34),
          ),
        ],
      ),
    );
  }
}

class _DeleteSmartSceneSheet extends StatelessWidget {
  const _DeleteSmartSceneSheet({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4E4E7),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Delete Smart Scene',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFFFF5A52)),
              ),
              const SizedBox(height: 20),
              const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
              const SizedBox(height: 24),
              Text(
                'Are you sure you want to delete the scene\n"$title"?',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, height: 1.4, color: Color(0xFF191919)),
              ),
              const SizedBox(height: 24),
              const Divider(height: 1, thickness: 1, color: Color(0xFFEDEDF0)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEBEDF8),
                          foregroundColor: const Color(0xFF3F5CFF),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(29)),
                        ),
                        child: const Text('Cancel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3F5CFF),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(29)),
                        ),
                        child: const Text('Yes, Delete', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeletedSuccessSheet extends StatelessWidget {
  const _DeletedSuccessSheet({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4E4E7),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 26),
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(color: Color(0xFF3F5CFF), shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 52),
              ),
              const SizedBox(height: 28),
              Text(
                'Scene "$title" successfully\ndeleted!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, height: 1.5, color: Color(0xFF191919)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogSection {
  const _LogSection({required this.day, required this.monthYear, required this.weekday, required this.items});

  final String day;
  final String monthYear;
  final String weekday;
  final List<_LogItem> items;
}

class _LogItem {
  const _LogItem({required this.title, required this.time, required this.succeeded});

  final String title;
  final String time;
  final bool succeeded;
}