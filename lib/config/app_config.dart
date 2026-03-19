// lib/config/app_config.dart
// ============================================================
// Configuración global de la app
// Aquí centralizas las URLs y constantes
// ============================================================

class AppConfig {
  // ── Configuración de la API ──
  // Cambia esta URL según tu entorno:
  //
  // Emulador Android:    http://10.0.2.2:3000/api
  // Navegador (Chrome):  http://localhost:3000/api
  // Dispositivo físico:  http://TU_IP_LOCAL:3000/api
  //
  // Para saber tu IP local, ejecuta 'ipconfig' en la terminal de Windows
  // y busca la dirección IPv4 (ej: 192.168.1.100)

  static const String apiBaseUrl = 'http://localhost:3000/api'; //web
  // static const String apiBaseUrl = 'http://10.0.2.2:3000/api'; //cell

  // ── Timeouts ──
  static const int connectionTimeout = 30; // segundos
  static const int receiveTimeout = 30; // segundos
}
