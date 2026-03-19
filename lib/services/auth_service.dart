// lib/services/auth_service.dart
// ============================================================
// Servicio de Autenticación
// Maneja login, registro y sesión del usuario
// ============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  final ApiService _apiService;

  // Estado del usuario
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;

  // ── Getters ──
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;

  AuthService(this._apiService);

  // ============================================================
  // REGISTRO
  // ============================================================
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('auth/register', {
        'fullName': fullName,
        'email': email,
        'password': password,
      });

      // Guarda el token recibido
      if (response['token'] != null) {
        await _saveToken(response['token']);
        _apiService.setToken(response['token']);
      }

      // Guarda los datos del usuario
      if (response['user'] != null) {
        _currentUser = UserModel.fromJson(response['user']);
      }

      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // LOGIN
  // ============================================================
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('auth/login', {
        'email': email,
        'password': password,
      });

      // Guarda el token recibido
      if (response['token'] != null) {
        await _saveToken(response['token']);
        _apiService.setToken(response['token']);
      }

      // Guarda los datos del usuario
      if (response['user'] != null) {
        _currentUser = UserModel.fromJson(response['user']);
      }

      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // CERRAR SESIÓN
  // ============================================================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');

    _currentUser = null;
    _isAuthenticated = false;
    _apiService.setToken('');
    notifyListeners();
  }

  // ============================================================
  // VERIFICAR SESIÓN GUARDADA (al abrir la app)
  // ============================================================
  Future<void> checkSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null && token.isNotEmpty) {
      _apiService.setToken(token);

      try {
        // Intenta obtener los datos del usuario con el token guardado
        final response = await _apiService.get('auth/profile');
        _currentUser = UserModel.fromJson(response);
        _isAuthenticated = true;
      } catch (e) {
        // Token inválido o expirado
        await logout();
      }
    }
    notifyListeners();
  }

  // ── Guardar token en almacenamiento local ──
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // ── Limpiar mensaje de error ──
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
