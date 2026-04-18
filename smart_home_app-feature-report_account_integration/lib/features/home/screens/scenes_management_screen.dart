import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:smart_home_app/core/repositories/device_repository.dart';
import 'package:smart_home_app/core/services/backend_api_service.dart';

class ScenesManagementScreen extends StatefulWidget {
  final String homeId;
  final String homeName;

  const ScenesManagementScreen({
    super.key,
    required this.homeId,
    required this.homeName,
  });

  @override
  State<ScenesManagementScreen> createState() => _ScenesManagementScreenState();
}

class _ScenesManagementScreenState extends State<ScenesManagementScreen> {
  late Future<List<dynamic>> _scenesFuture;
  final _sceneName = TextEditingController();
  final _sceneDescription = TextEditingController();
  final Map<String, bool> _selectedDevices = {};

  @override
  void initState() {
    super.initState();
    _refreshScenes();
  }

  void _refreshScenes() {
    _scenesFuture = BackendApiService.instance.getScenesByHome(homeId: widget.homeId);
  }

  void _showCreateSceneDialog() {
    final devices = DeviceRepository.instance.devicesNotifier.value;
    _selectedDevices.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Scene'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _sceneName,
                decoration: const InputDecoration(
                  labelText: 'Scene Name',
                  hintText: 'e.g., Good Morning',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _sceneDescription,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'What does this scene do?',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              const Text('Select Devices:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...devices.map((device) {
                return CheckboxListTile(
                  title: Text(device.name),
                  subtitle: Text(
                    device.connectionType == 'Wi-Fi' ? 'Turn ON' : (device.room ?? ''),
                  ),
                  value: _selectedDevices[device.id] ?? false,
                  onChanged: (value) {
                    setState(() {
                      _selectedDevices[device.id] = value ?? false;
                    });
                  },
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = _sceneName.text.trim();
              final description = _sceneDescription.text.trim();

              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Scene name is required')),
                );
                return;
              }

              final actions = _selectedDevices.entries
                  .where((e) => e.value)
                  .map((e) => {
                'deviceId': e.key,
                'state': true, // Default to ON for new scene
              })
                  .toList();

              final result = await BackendApiService.instance.createScene(
                homeId: widget.homeId,
                name: name,
                description: description,
                actions: actions,
              );

              Navigator.pop(context);

              if (result != null) {
                _sceneName.clear();
                _sceneDescription.clear();
                _refreshScenes();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Scene "$name" created')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to create scene')),
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          '${widget.homeName} Scenes',
          style: const TextStyle(
            fontSize: 18,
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
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _scenesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3F54DE)),
              ),
            );
          }

          final scenes = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (scenes.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const Icon(Icons.auto_awesome, size: 48, color: Color(0xFFD1D5DB)),
                        const SizedBox(height: 12),
                        const Text('No scenes created'),
                      ],
                    ),
                  ),
                )
              else
                ...scenes.map((scene) {
                  List<dynamic> actions = [];
                  final dynamic rawActions = scene['actions'];
                  if (rawActions is String && rawActions.isNotEmpty) {
                    try {
                      final dynamic decoded = jsonDecode(rawActions);
                      if (decoded is List) {
                        actions = decoded;
                      }
                    } catch (_) {
                      actions = [];
                    }
                  } else if (rawActions is List) {
                    actions = rawActions;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      elevation: 1,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          scene['name'] ?? 'Unnamed Scene',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${actions.length} device${actions.length != 1 ? 's' : ''}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.play_circle_filled),
                          color: const Color(0xFF3F54DE),
                          onPressed: () async {
                            final result = await BackendApiService.instance
                                .triggerScene(sceneId: scene['id']);
                            final success = result != null &&
                                (result['success'] == true || result['message'] != null);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? 'Scene triggered'
                                        : 'Failed to trigger scene',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateSceneDialog,
        backgroundColor: const Color(0xFF3F54DE),
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _sceneName.dispose();
    _sceneDescription.dispose();
    super.dispose();
  }
}
