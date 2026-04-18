import 'package:flutter/foundation.dart';
import 'package:smart_home_app/core/services/backend_api_service.dart';

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.createdAt,
  });

  factory UserModel.fromBackendJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      role: json['role'] ?? 'user',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }
}

class AuthRepository {
  AuthRepository._privateConstructor();

  static final AuthRepository instance = AuthRepository._privateConstructor();

  final ValueNotifier<UserModel?> currentUserNotifier =
      ValueNotifier<UserModel?>(null);
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> errorNotifier = ValueNotifier(null);
  final ValueNotifier<bool> isAuthenticatedNotifier = ValueNotifier(false);

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final response = await BackendApiService.instance.register(
        email: email,
        password: password,
        fullName: fullName,
      );

      if (response != null && response['user'] != null) {
        currentUserNotifier.value =
            UserModel.fromBackendJson(response['user']);
        isAuthenticatedNotifier.value = true;
        return true;
      } else {
        errorNotifier.value = response?['error'] ?? 'Registration failed';
        return false;
      }
    } catch (e) {
      errorNotifier.value = 'Registration error: $e';
      print('Error during registration: $e');
      return false;
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final response = await BackendApiService.instance.login(
        email: email,
        password: password,
      );

      if (response != null && response['user'] != null) {
        currentUserNotifier.value =
            UserModel.fromBackendJson(response['user']);
        isAuthenticatedNotifier.value = true;
        return true;
      } else {
        errorNotifier.value = response?['error'] ?? 'Login failed';
        isAuthenticatedNotifier.value = false;
        return false;
      }
    } catch (e) {
      errorNotifier.value = 'Login error: $e';
      isAuthenticatedNotifier.value = false;
      print('Error during login: $e');
      return false;
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  Future<void> loadProfile() async {
    isLoadingNotifier.value = true;
    errorNotifier.value = null;

    try {
      final profile = await BackendApiService.instance.getProfile();

      if (profile != null) {
        currentUserNotifier.value = UserModel.fromBackendJson(profile);
        isAuthenticatedNotifier.value = true;
      } else {
        currentUserNotifier.value = null;
        isAuthenticatedNotifier.value = false;
      }
    } catch (e) {
      errorNotifier.value = 'Failed to load profile: $e';
      print('Error loading profile: $e');
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  Future<void> logout() async {
    isLoadingNotifier.value = true;
    isAuthenticatedNotifier.value = false;
    currentUserNotifier.value = null;
    errorNotifier.value = null;

    try {
      await BackendApiService.instance.logout();
    } catch (e) {
      print('Error during logout: $e');
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  bool get isAuthenticated => isAuthenticatedNotifier.value;
  UserModel? get currentUser => currentUserNotifier.value;
  String? get lastError => errorNotifier.value;
  bool get isLoading => isLoadingNotifier.value;

  void clearError() {
    errorNotifier.value = null;
  }
}
