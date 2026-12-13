import 'package:material_ui/material_ui.dart';

import 'profile.dart';
import 'ritmo_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.onRegistered, this.onBack});

  final ValueChanged<Profile> onRegistered;
  final VoidCallback? onBack;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _age = TextEditingController();
  final _country = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _age.dispose();
    _country.dispose();
    super.dispose();
  }

  // O perfil do laboratório vive durante a sessão e guarda só dados de perfil.
  void _register() {
    if (!_formKey.currentState!.validate()) return;
    widget.onRegistered(
      Profile(
        name: _name.text.trim(),
        username: _username.text.trim(),
        age: int.parse(_age.text.trim()),
        country: _country.text.trim(),
      ),
    );
  }

  String? _validateAge(String? value) {
    final age = int.tryParse(value?.trim() ?? '');
    return age == null || age < 1 || age > 120
        ? 'Informe uma idade de 1 a 120.'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return AccessPage(
      title: 'Criar uma conta',
      description: 'Monte sua rotina com um perfil temporário.',
      form: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: requiredField,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _username,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Usuário'),
              validator: requiredField,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _age,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Idade'),
              validator: _validateAge,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _country,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'País'),
              validator: requiredField,
            ),
            const SizedBox(height: 12),
            TextFormField(
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Senha'),
              validator: (value) => (value?.trim().length ?? 0) < 6
                  ? 'Use pelo menos 6 caracteres.'
                  : null,
              onFieldSubmitted: (_) => _register(),
            ),
            const SizedBox(height: 18),
            FilledButton(onPressed: _register, child: const Text('Cadastrar')),
            if (widget.onBack != null)
              TextButton(
                onPressed: widget.onBack,
                child: const Text('Já tenho conta'),
              ),
          ],
        ),
      ),
    );
  }
}
