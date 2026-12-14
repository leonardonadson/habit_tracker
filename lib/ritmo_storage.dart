import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'habit.dart';
import 'profile.dart';

String localDay(DateTime date) => date.toIso8601String().split('T').first;

class Routine {
  Routine(this.habits, this.completions);

  final List<Habit> habits;
  final Map<String, Set<int>> completions;

  factory Routine.fromJson(Map<String, dynamic> values) => Routine(
    (values['habits'] as List<dynamic>)
        .map((entry) => Habit.fromJson(entry as Map<String, dynamic>))
        .toList(),
    {
      for (final entry
          in (values['completions'] as Map<String, dynamic>).entries)
        entry.key: (entry.value as List<dynamic>).cast<int>().toSet(),
    },
  );

  Map<String, Object> toJson() => {
    'habits': [for (final habit in habits) habit.toJson()],
    'completions': {
      for (final entry in completions.entries) entry.key: entry.value.toList(),
    },
  };
}

class ReminderPreference {
  const ReminderPreference({this.enabled = false, this.minuteOfDay = 19 * 60});

  final bool enabled;
  final int minuteOfDay;
}

class RitmoStorage {
  final _preferences = SharedPreferencesAsync();
  final _passwordDerivation = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );
  Future<void> _lastRoutineWrite = Future<void>.value();

  static const _sessionKey = 'ritmo.session';
  static const _demoPasswords = {'demo': 'demo123', 'testuser': 'password123'};

  String _accountKey(String username) => 'ritmo.account.${_id(username)}';
  String _routineKey(String username) => 'ritmo.routine.${_id(username)}';
  String _reminderKey(String username) => 'ritmo.reminder.${_id(username)}';
  String _id(String username) =>
      Uri.encodeComponent(username.trim().toLowerCase());

  Future<Map<String, dynamic>?> _read(String key) async {
    final raw = await _preferences.getString(key);
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<String> _digest(String password, List<int> salt) async {
    final key = await _passwordDerivation.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return base64Encode(await key.extractBytes());
  }

  Future<Profile?> restoreSession() async {
    final username = await _preferences.getString(_sessionKey);
    if (username == null) return null;
    final account = await _read(_accountKey(username));
    return account == null ? null : Profile.fromJson(account);
  }

  Future<Profile?> signIn(String username, String password) async {
    final name = username.trim().toLowerCase();
    final accountKey = _accountKey(name);
    final account = await _read(accountKey);
    if (_demoPasswords.containsKey(name)) {
      if (_demoPasswords[name] != password) return null;
      final profile = account == null
          ? Profile(
              name: 'Ana Martins',
              username: name,
              age: 26,
              country: 'Brasil',
              isDemo: true,
            )
          : Profile.fromJson(account);
      if (account == null) {
        await _preferences.setString(accountKey, jsonEncode(profile.toJson()));
      }
      await _preferences.setString(_sessionKey, profile.username);
      return profile;
    }

    if (account == null) return null;
    final salt = base64Decode(account['passwordSalt'] as String);
    if (await _digest(password, salt) != account['passwordDigest']) return null;
    final profile = Profile.fromJson(account);
    await _preferences.setString(_sessionKey, profile.username);
    return profile;
  }

  Future<bool> register(
    Profile profile,
    String password,
    List<Habit> habits,
  ) async {
    final username = profile.username.trim().toLowerCase();
    final key = _accountKey(username);
    if (_demoPasswords.containsKey(username) ||
        await _preferences.getString(key) != null) {
      return false;
    }
    final salt = SecretKeyData.random(length: 16).bytes;
    final digest = await _digest(password, salt);
    await saveRoutine(username, Routine(habits, {}));
    await _preferences.setString(
      key,
      jsonEncode({
        ...profile.toJson(),
        'passwordSalt': base64Encode(salt),
        'passwordDigest': digest,
      }),
    );
    await _preferences.setString(_sessionKey, profile.username);
    return true;
  }

  Future<void> signOut() => _preferences.remove(_sessionKey);

  Future<void> saveProfile(Profile profile) async {
    final key = _accountKey(profile.username);
    final account = await _read(key);
    if (account == null) throw StateError('Perfil indisponível.');
    await _preferences.setString(
      key,
      jsonEncode({...account, ...profile.toJson()}),
    );
  }

  Future<ReminderPreference> loadReminder(String username) async {
    final saved = await _read(_reminderKey(username));
    return saved == null
        ? const ReminderPreference()
        : ReminderPreference(
            enabled: saved['enabled'] as bool,
            minuteOfDay: saved['minuteOfDay'] as int,
          );
  }

  Future<void> saveReminder(String username, ReminderPreference preference) {
    return _preferences.setString(
      _reminderKey(username),
      jsonEncode({
        'enabled': preference.enabled,
        'minuteOfDay': preference.minuteOfDay,
      }),
    );
  }

  Future<Routine> loadRoutine(Profile profile) async {
    await _lastRoutineWrite;
    final saved = await _read(_routineKey(profile.username));
    if (saved != null) return Routine.fromJson(saved);

    final routine = profile.isDemo
        ? Routine(List.of(starterHabits), {
            localDay(DateTime.now()): {starterHabits.last.id},
          })
        : Routine([], {});
    await saveRoutine(profile.username, routine);
    return routine;
  }

  // Uma gravação reúne a lista e as conclusões para que exclusões sejam consistentes.
  Future<void> saveRoutine(String username, Routine routine) {
    final snapshot = jsonEncode(routine.toJson());
    final write = _lastRoutineWrite.then(
      (_) => _preferences.setString(_routineKey(username), snapshot),
    );
    _lastRoutineWrite = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }
}
