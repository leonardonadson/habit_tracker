import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

@JS('Notification')
external JSFunction? get _browserNotification;

class DeviceNotifications {
  final _timers = <int, Timer>{};

  Future<bool> permission({bool request = false}) async {
    if (_browserNotification == null) return false;
    if (web.Notification.permission == 'default' && request) {
      return (await web.Notification.requestPermission().toDart).toDart ==
          'granted';
    }
    return web.Notification.permission == 'granted';
  }

  Future<void> replace(List<int?> minutes, String body) async {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    for (final (slot, minute) in minutes.indexed) {
      if (minute != null) _schedule(slot, minute, body);
    }
  }

  void _schedule(int slot, int minute, String body) {
    final now = DateTime.now();
    final today = DateTime(
      now.year,
      now.month,
      now.day,
      minute ~/ 60,
      minute % 60,
    );
    final next = today.isAfter(now)
        ? today
        : DateTime(now.year, now.month, now.day + 1, minute ~/ 60, minute % 60);
    _timers[slot] = Timer(next.difference(now), () {
      if (web.Notification.permission != 'granted') return;
      _schedule(slot, minute, body);
      web.Notification(
        'Ritmo · Lembrete de hábitos',
        web.NotificationOptions(body: body),
      );
    });
  }

  Future<void> test() async {
    web.Notification(
      'Ritmo · Notificação de teste',
      web.NotificationOptions(
        body: 'Seu navegador está pronto para receber lembretes.',
      ),
    );
  }
}
