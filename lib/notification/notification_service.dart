// lib/notificacioneslocales/notification_service.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:login/main.dart'; // navigatorKey y handlePushNavigation

class NotificationService {
  NotificationService._();
  static final NotificationService I = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Zona horaria
    tzdata.initializeTimeZones();

    // Inicialización
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        final payload = response.payload;

        // Si no hay payload, navega por defecto (reutiliza tu handler)
        if (payload == null || payload.isEmpty) {
          await handlePushNavigation(null, local: const {});
          return;
        }

        // Intentamos parsear JSON: { "route": "...", ... }
        try {
          final map = Map<String, dynamic>.from(jsonDecode(payload));
          await handlePushNavigation(null, local: map);
        } catch (_) {
          // Si no es JSON, asume que es una ruta directa en el payload
          await handlePushNavigation(null, local: {'route': payload});
        }
      },
    );

    // Permisos Android 13+
    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    // Canales
    await _createNotificationChannels();
  }

  /// Crea los canales para locales y FCM (Android).
  Future<void> _createNotificationChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    const localChannel = AndroidNotificationChannel(
      'patient_daily_ch',
      'Recordatorios diarios',
      description: 'Notificaciones programadas por el usuario',
      importance: Importance.max,
    );

    const fcmChannel = AndroidNotificationChannel(
      'patient_server_ch',
      'Mensajes del servidor',
      description: 'Notificaciones enviadas desde FCM',
      importance: Importance.high,
    );

    await android.createNotificationChannel(localChannel);
    await android.createNotificationChannel(fcmChannel);
  }

  // Detalles por defecto (local)
  static const _androidDetails = AndroidNotificationDetails(
    'patient_daily_ch',
    'Recordatorios diarios',
    importance: Importance.max,
    priority: Priority.high,
  );

  static const _iosDetails = DarwinNotificationDetails();

  static const _details = NotificationDetails(
    android: _androidDetails,
    iOS: _iosDetails,
  );

  /// Mostrar inmediatamente (útil para pruebas en foreground)
  Future<void> showNow({
    required String title,
    required String body,
    String? payload, // mejor en JSON: {"route": "...", ...}
  }) async {
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      _details,
      payload: payload,
    );
  }

  /// Programar notificación diaria a la misma hora
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    String? payload, // mejor en JSON
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  Future<void> cancel(int id) => _plugin.cancel(id);
  Future<void> cancelAll() => _plugin.cancelAll();
}
