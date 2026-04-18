import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:smart_home_app/core/services/backend_api_service.dart';

class SceneModel {
  final String id;
  final String homeId;
  final String name;
  String? description;
  List<Map<String, dynamic>> actions;
  final DateTime createdAt;

  SceneModel({
    required this.id,
    required this.homeId,
    required this.name,
    this.description,
    this.actions = const [],
    required this.createdAt,
  });

  factory SceneModel.fromBackendJson(Map<String, dynamic> json) {
    return SceneModel(
      id: json['id'] ?? '',
      homeId: json['home_id'] ?? '',
      name: json['name'] ?? 'Unknown Scene',
      description: json['description'],
      actions: json['actions'] != null
          ? List<Map<String, dynamic>>.from(
              (json['actions'] is String
                  ? List.from(jsonDecode(json['actions']) as List? ?? [])
                  : (json['actions'] as List? ?? [])))
          : [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }
}

class SceneRepository {
  SceneRepository._privateConstructor();

  static final SceneRepository instance =
      SceneRepository._privateConstructor();

  final ValueNotifier<List<SceneModel>> scenesNotifier =
      ValueNotifier([]);
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> errorNotifier = ValueNotifier(null);

  Future<void> loadScenesForHome(String homeId) async {
    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final scenes =
          await BackendApiService.instance.getScenesByHome(homeId: homeId);

      if (scenes.isNotEmpty) {
        scenesNotifier.value = scenes
            .map((s) => SceneModel.fromBackendJson(s as Map<String, dynamic>))
            .toList();
      } else {
        scenesNotifier.value = [];
      }
    } catch (e) {
      errorNotifier.value = 'Failed to load scenes: $e';
      print('Error loading scenes: $e');
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  Future<bool> createScene({
    required String homeId,
    required String name,
    required String description,
    required List<Map<String, dynamic>> actions,
  }) async {
    try {
      final result = await BackendApiService.instance.createScene(
        homeId: homeId,
        name: name,
        description: description,
        actions: actions,
      );

      if (result != null) {
        final newScene = SceneModel.fromBackendJson(result);
        scenesNotifier.value = [...scenesNotifier.value, newScene];
        return true;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to create scene: $e';
      print('Error creating scene: $e');
      return false;
    }
  }

  Future<bool> triggerScene(String sceneId) async {
    try {
      final result =
          await BackendApiService.instance.triggerScene(sceneId: sceneId);

      if (result != null) {
        return result['success'] ?? result['message'] != null;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to trigger scene: $e';
      print('Error triggering scene: $e');
      return false;
    }
  }

  Future<bool> deleteScene(String sceneId) async {
    try {
      final success =
          await BackendApiService.instance.deleteScene(sceneId);

      if (success) {
        scenesNotifier.value =
            scenesNotifier.value.where((s) => s.id != sceneId).toList();
        return true;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to delete scene: $e';
      print('Error deleting scene: $e');
      return false;
    }
  }

  void clearError() {
    errorNotifier.value = null;
  }

  void clear() {
    scenesNotifier.value = [];
    errorNotifier.value = null;
  }
}
