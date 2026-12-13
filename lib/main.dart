import 'package:material_ui/material_ui.dart';

import 'register_screen.dart';
import 'ritmo_theme.dart';

void main() => runApp(const RitmoApp());

class RitmoApp extends StatelessWidget {
  const RitmoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ritmo',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ritmoTheme(),
      home: Builder(
        builder: (context) => RegisterScreen(
          onRegistered: (profile) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Perfil de ${profile.firstName} criado.')),
            );
          },
        ),
      ),
    );
  }
}
