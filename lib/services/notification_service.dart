// lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // ── Inicializar el servicio ──
  Future<void> init() async {
    if (_initialized) return;

    // Configurar zona horaria
    tz_data.initializeTimeZones();

    // Configuración Android
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  // ── Pedir permiso de notificaciones (Android 13+) ──
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  // ── Programar notificación para una medicina ──
  // Programa 3 notificaciones: 7 días antes, 3 días antes, y el día del vencimiento
  Future<void> scheduleMedicineNotifications({
    required int medicineId,
    required String medicineName,
    required DateTime expirationDate,
  }) async {
    // Cancelar notificaciones anteriores de esta medicina
    await cancelMedicineNotifications(medicineId);

    final now = DateTime.now();

    // Notificación 7 días antes
    final sevenDaysBefore = expirationDate.subtract(const Duration(days: 7));
    if (sevenDaysBefore.isAfter(now)) {
      await _scheduleNotification(
        id: medicineId * 10 + 1,
        title: '⚠️ Medicina por vencer',
        body: '$medicineName vence en 7 días (${_formatDate(expirationDate)})',
        scheduledDate: sevenDaysBefore,
      );
    }

    // Notificación 3 días antes
    final threeDaysBefore = expirationDate.subtract(const Duration(days: 3));
    if (threeDaysBefore.isAfter(now)) {
      await _scheduleNotification(
        id: medicineId * 10 + 2,
        title: '🟠 Medicina próxima a vencer',
        body: '$medicineName vence en 3 días (${_formatDate(expirationDate)})',
        scheduledDate: threeDaysBefore,
      );
    }

    // Notificación el día del vencimiento
    if (expirationDate.isAfter(now)) {
      await _scheduleNotification(
        id: medicineId * 10 + 3,
        title: '🔴 Medicina vencida hoy',
        body: '$medicineName venció hoy (${_formatDate(expirationDate)})',
        scheduledDate: expirationDate,
      );
    }
  }

  // ── Programar una notificación individual ──
  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    // Programar a las 9:00 AM del día indicado
    final scheduleAt = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      9,
      0,
      0,
    );

    const androidDetails = AndroidNotificationDetails(
      'medicine_expiration',
      'Vencimiento de medicinas',
      channelDescription: 'Notificaciones sobre medicinas próximas a vencer',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduleAt, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: null,
    );
  }

  // ── Cancelar notificaciones de una medicina ──
  Future<void> cancelMedicineNotifications(int medicineId) async {
    await _plugin.cancel(medicineId * 10 + 1);
    await _plugin.cancel(medicineId * 10 + 2);
    await _plugin.cancel(medicineId * 10 + 3);
  }

  // ── Cancelar todas las notificaciones ──
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ── Mostrar notificación inmediata (para pruebas) ──
  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Pruebas',
      channelDescription: 'Canal de pruebas',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      0,
      '✅ Notificaciones activas',
      'Las notificaciones de tu app están funcionando correctamente',
      details,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
