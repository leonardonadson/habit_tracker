import 'package:material_ui/material_ui.dart';

import 'habit_tracker_screen.dart';
import 'login_screen.dart';
import 'profile.dart';
import 'ritmo_storage.dart';
import 'ritmo_theme.dart';

void main() => runApp(const RitmoApp());

class RitmoApp extends StatefulWidget {
  const RitmoApp({super.key});

  @override
  State<RitmoApp> createState() => _RitmoAppState();
}

class _RitmoAppState extends State<RitmoApp> {
  final _storage = RitmoStorage();
  Profile? _profile;
  bool _loading = true;
  bool _restoreFailed = false;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final profile = await _storage.restoreSession();
      if (mounted) setState(() => _profile = profile);
    } catch (_) {
      if (mounted) setState(() => _restoreFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    await _storage.signOut();
    if (mounted) setState(() => _profile = null);
  }

  Widget _screen() {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_restoreFailed) {
      return AccessPage(
        title: 'Não foi possível recuperar a sessão',
        description: 'Verifique se o armazenamento local está disponível.',
        form: FilledButton(
          onPressed: () {
            setState(() {
              _loading = true;
              _restoreFailed = false;
            });
            _restore();
          },
          child: const Text('Tentar novamente'),
        ),
      );
    }
    final profile = _profile;
    return profile != null
        ? HabitTrackerScreen(
            profile: profile,
            storage: _storage,
            onProfileChanged: (profile) => setState(() => _profile = profile),
            onSignOut: _signOut,
          )
        : LoginScreen(
            storage: _storage,
            onAuthenticated: (profile) => setState(() => _profile = profile),
          );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ritmo',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ritmoTheme(),
      home: _screen(),
    );
  }
}
