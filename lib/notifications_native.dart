import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class DeviceNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'ritmo_reminders',
      'Lembretes do Ritmo',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<bool> _initialize() async {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    if (!_initialized) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _initialized = true;
    }
    return true;
  }

  Future<bool> permission({bool request = false}) async {
    if (!await _initialize()) return false;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()!;
      if ((await ios.checkPermissions())?.isEnabled == true) return true;
      return request &&
          await ios.requestPermissions(alert: true, sound: true) == true;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()!;
    if (await android.areNotificationsEnabled() == true) return true;
    return request && await android.requestNotificationsPermission() == true;
  }

  Future<void> replace(List<int?> minutes, String body) async {
    if (!await _initialize()) return;
    for (var slot = 0; slot < 3; slot++) {
      await _plugin.cancel(id: slot);
    }
    if (minutes.whereType<int>().isEmpty) return;

    tz_data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    final location = tz.getLocation(zone.identifier);
    final now = tz.TZDateTime.now(location);
    for (final (slot, minute) in minutes.indexed) {
      if (minute == null) continue;
      final today = tz.TZDateTime(
        location,
        now.year,
        now.month,
        now.day,
        minute ~/ 60,
        minute % 60,
      );
      final next = today.isAfter(now)
          ? today
          : tz.TZDateTime(
              location,
              now.year,
              now.month,
              now.day + 1,
              minute ~/ 60,
              minute % 60,
            );
      await _plugin.zonedSchedule(
        id: slot,
        title: 'Ritmo · Lembrete de hábitos',
        body: body,
        scheduledDate: next,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> test() => _plugin.show(
    id: 3,
    title: 'Ritmo · Notificação de teste',
    body: 'Seu dispositivo está pronto para receber lembretes.',
    notificationDetails: _details,
  );
}
