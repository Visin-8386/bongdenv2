import 'package:flutter/foundation.dart';
import 'package:smart_home_app/core/services/backend_api_service.dart';

class HomeModel {
  final String id;
  final String name;
  String? address;
  DateTime createdAt;
  DateTime updatedAt;
  List<dynamic> devices;

  HomeModel({
    required this.id,
    required this.name,
    this.address,
    required this.createdAt,
    required this.updatedAt,
    this.devices = const [],
  });

  factory HomeModel.fromBackendJson(Map<String, dynamic> json) {
    return HomeModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Home',
      address: json['address'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      devices: json['devices'] ?? [],
    );
  }
}

class HomeRepository {
  HomeRepository._privateConstructor();

  static final HomeRepository instance = HomeRepository._privateConstructor();

  final ValueNotifier<List<HomeModel>> homesNotifier = ValueNotifier([]);
  final ValueNotifier<HomeModel?> selectedHomeNotifier =
      ValueNotifier<HomeModel?>(null);
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> errorNotifier = ValueNotifier(null);

  Future<void> loadHomes() async {
    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final homes = await BackendApiService.instance.getHomes();

      if (homes.isNotEmpty) {
        homesNotifier.value = homes
            .map((h) => HomeModel.fromBackendJson(h as Map<String, dynamic>))
            .toList();

        // Select first home by default
        if (selectedHomeNotifier.value == null && homesNotifier.value.isNotEmpty) {
          selectedHomeNotifier.value = homesNotifier.value[0];
        }
      }
    } catch (e) {
      errorNotifier.value = 'Failed to load homes: $e';
      print('Error loading homes: $e');
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  Future<bool> createHome({
    required String name,
    required String address,
  }) async {
    try {
      final result = await BackendApiService.instance.createHome(
        name: name,
        address: address,
      );

      if (result != null) {
        final newHome = HomeModel.fromBackendJson(result);
        homesNotifier.value = [...homesNotifier.value, newHome];
        return true;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to create home: $e';
      print('Error creating home: $e');
      return false;
    }
  }

  Future<bool> updateHome({
    required String homeId,
    required String name,
    required String address,
  }) async {
    try {
      final result = await BackendApiService.instance
          .updateHome(homeId: homeId, name: name, address: address);

      if (result != null) {
        final updatedHome = HomeModel.fromBackendJson(result);
        final index =
            homesNotifier.value.indexWhere((h) => h.id == homeId);

        if (index != -1) {
          homesNotifier.value[index] = updatedHome;
          if (selectedHomeNotifier.value?.id == homeId) {
            selectedHomeNotifier.value = updatedHome;
          }
          homesNotifier.value = [...homesNotifier.value];
        }

        return true;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to update home: $e';
      print('Error updating home: $e');
      return false;
    }
  }

  Future<bool> deleteHome(String homeId) async {
    try {
      final success =
          await BackendApiService.instance.deleteHome(homeId);

      if (success) {
        homesNotifier.value =
            homesNotifier.value.where((h) => h.id != homeId).toList();

        if (selectedHomeNotifier.value?.id == homeId) {
          selectedHomeNotifier.value = homesNotifier.value.isNotEmpty
              ? homesNotifier.value[0]
              : null;
        }

        return true;
      }
      return false;
    } catch (e) {
      errorNotifier.value = 'Failed to delete home: $e';
      print('Error deleting home: $e');
      return false;
    }
  }

  void selectHome(String homeId) {
    final home =
        homesNotifier.value.firstWhere((h) => h.id == homeId,
            orElse: () => HomeModel(
                  id: '',
                  name: '',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ));

    if (home.id.isNotEmpty) {
      selectedHomeNotifier.value = home;
    }
  }

  Future<HomeModel?> getHomeDetails(String homeId) async {
    try {
      final result =
          await BackendApiService.instance.getHome(homeId);

      if (result != null) {
        return HomeModel.fromBackendJson(result);
      }
      return null;
    } catch (e) {
      print('Error fetching home details: $e');
      return null;
    }
  }

  void clearError() {
    errorNotifier.value = null;
  }

  void clear() {
    homesNotifier.value = [];
    selectedHomeNotifier.value = null;
    errorNotifier.value = null;
  }
}
