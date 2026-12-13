import 'package:material_ui/material_ui.dart';

import 'profile.dart';
import 'register_screen.dart';
import 'ritmo_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onAuthenticated});

  final ValueChanged<Profile> onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _openDemo(String username) {
    widget.onAuthenticated(
      Profile(
        name: 'Ana Martins',
        username: username,
        age: 26,
        country: 'Brasil',
        isDemo: true,
      ),
    );
  }

  // As duas credenciais de demonstração vêm do laboratório e do protótipo.
  void _login() {
    if (!_formKey.currentState!.validate()) return;
    final username = _username.text.trim().toLowerCase();
    final password = _password.text;
    if ((username == 'demo' && password == 'demo123') ||
        (username == 'testuser' && password == 'password123')) {
      _openDemo(username);
      return;
    }
    setState(() => _error = 'Usuário ou senha incorretos.');
  }

  void _clearError(String _) {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _openRegistration() async {
    final profile = await Navigator.of(context).push<Profile>(
      MaterialPageRoute(
        builder: (context) => RegisterScreen(
          onRegistered: (profile) => Navigator.of(context).pop(profile),
          onBack: () => Navigator.of(context).pop(),
        ),
      ),
    );
    if (mounted && profile != null) widget.onAuthenticated(profile);
  }

  @override
  Widget build(BuildContext context) {
    return AccessPage(
      title: 'Entrar',
      description: 'Acompanhe sua rotina de hábitos.',
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _username,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Usuário'),
              validator: requiredField,
              onChanged: _clearError,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              autofillHints: const [AutofillHints.password],
              decoration: const InputDecoration(labelText: 'Senha'),
              validator: requiredField,
              onChanged: _clearError,
              onFieldSubmitted: (_) => _login(),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(onPressed: _login, child: const Text('Entrar')),
            TextButton(
              onPressed: _openRegistration,
              child: const Text('Criar uma conta'),
            ),
            OutlinedButton(
              onPressed: () => _openDemo('demo'),
              child: const Text('Entrar com conta de demonstração'),
            ),
          ],
        ),
      ),
    );
  }
}
