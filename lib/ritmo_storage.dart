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
  const ReminderPreference({
    this.enabled = false,
    this.habitIds,
    this.minutes = const [null, null, 19 * 60],
  });

  final bool enabled;
  final Set<int>? habitIds;
  final List<int?> minutes;
}

class RitmoStorage {
  final _preferences = SharedPreferencesAsync();
  final _passwordDerivation = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );
  Future<void> _lastRoutineWrite = Future<void>.value();
  Future<void> _lastAccountWrite = Future<void>.value();

  static const _sessionKey = 'ritmo.session';
  static const _accountPrefix = 'ritmo.account.';
  static const _demoPasswords = {'demo': 'demo123', 'testuser': 'password123'};

  String _accountKey(String id) => '$_accountPrefix${_id(id)}';
  String _routineKey(String id) => 'ritmo.routine.${_id(id)}';
  String _reminderKey(String id) => 'ritmo.reminder.${_id(id)}';
  String _id(String name) => Uri.encodeComponent(name.trim().toLowerCase());

  Future<Map<String, dynamic>?> _read(String key) async {
    final raw = await _preferences.getString(key);
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  // A chave da conta permanece a mesma quando o usuário de login é alterado.
  Future<Map<String, dynamic>?> _findAccount(String username) async {
    final id = _id(username);
    final directKey = _accountKey(username);
    final direct = await _read(directKey);
    if (direct != null && _id(direct['username'] as String) == id) {
      return direct;
    }

    for (final key in await _preferences.getKeys()) {
      if (!key.startsWith(_accountPrefix) || key == directKey) continue;
      final account = await _read(key);
      if (account != null && _id(account['username'] as String) == id) {
        return account;
      }
    }
    return null;
  }

  Future<T> _writeAccount<T>(Future<T> Function() operation) {
    final write = _lastAccountWrite.then((_) => operation());
    _lastAccountWrite = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }

  Future<String> _digest(String password, List<int> salt) async {
    final key = await _passwordDerivation.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return base64Encode(await key.extractBytes());
  }

  Future<Profile?> restoreSession() async {
    final id = await _preferences.getString(_sessionKey);
    if (id == null) return null;
    final account = await _read(_accountKey(id));
    return account == null ? null : Profile.fromJson(account);
  }

  Future<Profile?> signIn(String username, String password) async {
    final name = username.trim().toLowerCase();
    await _lastAccountWrite;
    if (_demoPasswords.containsKey(name)) {
      if (_demoPasswords[name] != password) return null;
      final accountKey = _accountKey(name);
      final account = await _read(accountKey);
      final profile = account == null
          ? Profile(
              name: 'Ana Martins',
              username: name,
              age: 26,
              country: 'Brasil',
              isDemo: true,
              accountId: name,
            )
          : Profile.fromJson(account);
      if (account == null) {
        await _preferences.setString(accountKey, jsonEncode(profile.toJson()));
      }
      await _preferences.setString(_sessionKey, profile.storageId);
      return profile;
    }

    final account = await _findAccount(name);
    if (account == null) return null;
    final profile = Profile.fromJson(account);
    if (profile.isDemo) {
      if (_demoPasswords[profile.storageId] != password) return null;
    } else {
      final salt = base64Decode(account['passwordSalt'] as String);
      if (await _digest(password, salt) != account['passwordDigest']) {
        return null;
      }
    }
    await _preferences.setString(_sessionKey, profile.storageId);
    return profile;
  }

  Future<Profile?> register(
    Profile profile,
    String password,
    List<Habit> habits,
  ) async {
    final username = profile.username.trim().toLowerCase();
    if (_demoPasswords.containsKey(username)) return null;
    final salt = SecretKeyData.random(length: 16).bytes;
    final digest = await _digest(password, salt);
    return _writeAccount(() async {
      if (await _findAccount(username) != null) return null;
      final originalKey = _accountKey(username);
      final id = await _preferences.getString(originalKey) == null
          ? username
          : 'local-${base64UrlEncode(SecretKeyData.random(length: 16).bytes)}';
      final account = profile.copyWith(accountId: id);
      await saveRoutine(id, Routine(habits, {}));
      await _preferences.setString(
        _accountKey(id),
        jsonEncode({
          ...account.toJson(),
          'passwordSalt': base64Encode(salt),
          'passwordDigest': digest,
        }),
      );
      await _preferences.setString(_sessionKey, id);
      return account;
    });
  }

  Future<void> signOut() => _preferences.remove(_sessionKey);

  Future<bool> saveProfile(Profile profile) {
    return _writeAccount(() async {
      final username = profile.username.trim().toLowerCase();
      final id = profile.storageId;
      if (_demoPasswords.containsKey(username) && _id(username) != _id(id)) {
        return false;
      }
      final key = _accountKey(id);
      final account = await _read(key);
      if (account == null) throw StateError('Perfil indisponível.');
      final conflict = await _findAccount(username);
      if (conflict != null &&
          _id(Profile.fromJson(conflict).storageId) != _id(id)) {
        return false;
      }
      await _preferences.setString(
        key,
        jsonEncode({...account, ...profile.toJson()}),
      );
      return true;
    });
  }

  Future<ReminderPreference> loadReminder(String id) async {
    final saved = await _read(_reminderKey(id));
    if (saved == null) return const ReminderPreference(habitIds: {});
    final hours = saved['minutes'] as List<dynamic>?;
    final previous = saved['minuteOfDay'] as int? ?? 19 * 60;
    return ReminderPreference(
      enabled: saved['enabled'] as bool,
      habitIds: (saved['habitIds'] as List<dynamic>?)?.cast<int>().toSet(),
      minutes:
          hours?.cast<int?>() ??
          [
            previous < 12 * 60 ? previous : null,
            previous >= 12 * 60 && previous < 18 * 60 ? previous : null,
            previous >= 18 * 60 ? previous : null,
          ],
    );
  }

  Future<void> saveReminder(String id, ReminderPreference preference) {
    return _preferences.setString(
      _reminderKey(id),
      jsonEncode({
        'enabled': preference.enabled,
        'habitIds': preference.habitIds?.toList(),
        'minutes': preference.minutes,
      }),
    );
  }

  Future<Routine> loadRoutine(Profile profile) async {
    await _lastRoutineWrite;
    final saved = await _read(_routineKey(profile.storageId));
    if (saved != null) return Routine.fromJson(saved);

    final routine = profile.isDemo
        ? Routine(List.of(starterHabits), {
            localDay(DateTime.now()): {starterHabits.last.id},
          })
        : Routine([], {});
    await saveRoutine(profile.storageId, routine);
    return routine;
  }

  // Uma gravação reúne a lista e as conclusões para que exclusões sejam consistentes.
  Future<void> saveRoutine(String id, Routine routine) {
    final snapshot = jsonEncode(routine.toJson());
    final write = _lastRoutineWrite.then(
      (_) => _preferences.setString(_routineKey(id), snapshot),
    );
    _lastRoutineWrite = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }
}
