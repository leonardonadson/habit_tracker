import 'habit.dart';
import 'notifications_android.dart'
    if (dart.library.js_interop) 'notifications_web.dart';
import 'ritmo_storage.dart';

class ReminderPermissionDenied implements Exception {
  const ReminderPermissionDenied();
}

class Reminders {
  Reminders(this.storage);

  final RitmoStorage storage;
  final _device = DeviceNotifications();
  Future<void> _pending = Future<void>.value();

  Future<void> _enqueue(Future<void> Function() action) {
    final operation = _pending.then((_) => action());
    _pending = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }

  Future<void> _apply(ReminderPreference settings, List<Habit> habits) async {
    final selected = habits.where(
      (habit) => settings.habitIds?.contains(habit.id) ?? true,
    );
    if (settings.enabled && selected.isNotEmpty && await _device.permission()) {
      await _device.replace(
        settings.minutes,
        selected.map((habit) => habit.title).join(' · '),
      );
    } else {
      await _device.replace(const [], '');
    }
  }

  Future<void> restore(String id, List<Habit> habits) => _enqueue(() async {
    final saved = await storage.loadReminder(id);
    final selected = {
      for (final habit in habits)
        if (saved.habitIds?.contains(habit.id) ?? true) habit.id,
    };
    final settings = ReminderPreference(
      enabled: saved.enabled,
      habitIds: selected,
      minutes: saved.minutes,
    );
    if (saved.habitIds?.length != selected.length) {
      await storage.saveReminder(id, settings);
    }
    await _apply(settings, habits);
  });

  Future<void> save(
    String id,
    ReminderPreference settings,
    List<Habit> habits,
  ) async {
    if (settings.enabled && !await _device.permission(request: true)) {
      throw const ReminderPermissionDenied();
    }
    await _enqueue(() async {
      final previous = await storage.loadReminder(id);
      try {
        await _apply(settings, habits);
        await storage.saveReminder(id, settings);
      } catch (_) {
        await _apply(previous, habits);
        rethrow;
      }
    });
  }

  Future<void> stop() => _enqueue(() => _device.replace(const [], ''));

  Future<void> test() async {
    if (!await _device.permission(request: true)) {
      throw const ReminderPermissionDenied();
    }
    await _device.test();
  }
}
