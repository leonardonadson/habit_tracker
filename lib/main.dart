import 'package:material_ui/material_ui.dart';

import 'login_screen.dart';
import 'profile.dart';
import 'ritmo_theme.dart';

void main() => runApp(const RitmoApp());

class RitmoApp extends StatefulWidget {
  const RitmoApp({super.key});

  @override
  State<RitmoApp> createState() => _RitmoAppState();
}

class _RitmoAppState extends State<RitmoApp> {
  Profile? _profile;

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    return MaterialApp(
      title: 'Ritmo',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ritmoTheme(),
      home: profile != null
          ? AccessPage(
              title: 'Olá, ${profile.firstName}!',
              description: 'Sua sessão está aberta.',
              form: FilledButton(
                onPressed: () => setState(() => _profile = null),
                child: const Text('Sair da conta'),
              ),
            )
          : LoginScreen(
              onAuthenticated: (profile) => setState(() => _profile = profile),
            ),
    );
  }
}
