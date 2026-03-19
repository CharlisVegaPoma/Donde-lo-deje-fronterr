// lib/models/user_model.dart
// ============================================================
// Modelo de Usuario
// Convierte los datos JSON de la API a objetos Dart y viceversa
// Similar a una Interface en TypeScript
// ============================================================

class UserModel {
  final int? id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final bool? isActive;

  UserModel({
    this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.isActive,
  });

  // ── Crear un UserModel desde JSON (cuando llega de la API) ──
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      fullName: json['fullName'],
      avatarUrl: json['avatarUrl'],
      isActive: json['isActive'],
    );
  }

  // ── Convertir a JSON (cuando envías a la API) ──
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'fullName': fullName,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };
  }
}
