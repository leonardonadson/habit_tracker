import 'package:material_ui/material_ui.dart';

import 'profile.dart';
import 'register_screen.dart';
import 'ritmo_storage.dart';
import 'ritmo_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.storage,
    required this.onAuthenticated,
  });

  final RitmoStorage storage;
  final ValueChanged<Profile> onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _login(_username.text, _password.text);
  }

  Future<void> _login(String username, String password) async {
    if (_busy) return;
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final profile = await widget.storage.signIn(username, password);
      if (!mounted) return;
      if (profile == null) {
        setState(() => _error = 'Usuário ou senha incorretos.');
      } else {
        widget.onAuthenticated(profile);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Não foi possível acessar os dados locais.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _clearError(String _) {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _openRegistration() async {
    final profile = await Navigator.of(context).push<Profile>(
      MaterialPageRoute(
        builder: (context) => RegisterScreen(
          storage: widget.storage,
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
              decoration: const InputDecoration(labelText: 'Senha'),
              validator: requiredField,
              onChanged: _clearError,
              onFieldSubmitted: (_) => _submit(),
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
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: const Text('Entrar'),
            ),
            TextButton(
              onPressed: _busy ? null : _openRegistration,
              child: const Text('Criar uma conta'),
            ),
            OutlinedButton(
              onPressed: _busy ? null : () => _login('demo', 'demo123'),
              child: const Text('Entrar com conta de demonstração'),
            ),
          ],
        ),
      ),
    );
  }
}
