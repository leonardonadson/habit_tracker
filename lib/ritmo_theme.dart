import 'package:material_ui/material_ui.dart';

const ritmoBlue = Color(0xff2447c6);
const ritmoInk = Color(0xff182447);
const ritmoBackground = Color(0xfff5f8ff);

ThemeData ritmoTheme() {
  final colors = ColorScheme.fromSeed(seedColor: ritmoBlue)
      .copyWith(primary: ritmoBlue, onSurface: ritmoInk, surface: Colors.white);
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: ritmoBackground,
    appBarTheme: const AppBarTheme(backgroundColor: ritmoBackground),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ritmoBackground,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
    ),
  );
}

class RitmoWordmark extends StatelessWidget {
  const RitmoWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Ritmo',
      style: TextStyle(
        color: ritmoInk,
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.9,
      ),
    );
  }
}

class AccessPage extends StatelessWidget {
  const AccessPage({
    super.key,
    required this.title,
    required this.description,
    required this.form,
  });

  final String title;
  final String description;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: Color(0xffdce4f7)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const RitmoWordmark(),
                      const SizedBox(height: 20),
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(description),
                      const SizedBox(height: 24),
                      form,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String? requiredField(String? value) {
  return value == null || value.trim().isEmpty ? 'Preencha este campo.' : null;
}
