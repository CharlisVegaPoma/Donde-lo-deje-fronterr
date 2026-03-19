// lib/services/api_service.dart
// ============================================================
// Servicio principal de conexión con la API de NestJS
// Este archivo maneja todas las peticiones HTTP
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // ── URL base de tu API ──
  // Para emulador Android: 10.0.2.2
  // Para dispositivo físico o navegador: tu IP local (ej: 192.168.1.100)
  // static const String baseUrl = 'http://10.0.2.2:3000/api';

  // static const String baseUrl = 'http://localhost:3000/api';  //Web
  static const String baseUrl = 'http://192.168.3.99:3000/api'; //cell

  // Token de autenticación (lo guardaremos después del login)
  String? _token;

  // ── Setter para el token ──
  void setToken(String token) {
    _token = token;
  }

  // ── Headers comunes para todas las peticiones ──
  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // ============================================================
  // MÉTODOS HTTP GENÉRICOS
  // ============================================================

  // ── GET: Obtener datos ──
  Future<dynamic> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: _headers,
      );
      return _processResponse(response);
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // ── POST: Crear datos ──
  Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: _headers,
        body: jsonEncode(data),
      );
      return _processResponse(response);
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // ── PUT: Actualizar datos ──
  Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$endpoint'),
        headers: _headers,
        body: jsonEncode(data),
      );
      return _processResponse(response);
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // ── DELETE: Eliminar datos ──
  Future<dynamic> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$endpoint'),
        headers: _headers,
      );
      return _processResponse(response);
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // ============================================================
  // PROCESADOR DE RESPUESTAS
  // ============================================================
  dynamic _processResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        // Éxito: devuelve los datos decodificados
        if (response.body.isNotEmpty) {
          return jsonDecode(response.body);
        }
        return null;
      case 400:
        throw Exception('Solicitud incorrecta: ${response.body}');
      case 401:
        throw Exception('No autorizado. Inicia sesión nuevamente.');
      case 403:
        throw Exception('Acceso denegado.');
      case 404:
        throw Exception('Recurso no encontrado.');
      case 500:
        throw Exception('Error del servidor.');
      default:
        throw Exception('Error: ${response.statusCode}');
    }
  }
}
