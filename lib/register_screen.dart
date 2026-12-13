import 'package:material_ui/material_ui.dart';

import 'country_picker.dart';
import 'habit.dart';
import 'profile.dart';
import 'ritmo_storage.dart';
import 'ritmo_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.storage,
    required this.onRegistered,
    this.onBack,
  });

  final RitmoStorage storage;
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
  final _password = TextEditingController();
  final _selection = <int>{};
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _age.dispose();
    _country.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final profile = Profile(
      name: _name.text.trim(),
      username: _username.text.trim(),
      age: int.parse(_age.text.trim()),
      country: _country.text.trim(),
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final registered = await widget.storage.register(
        profile,
        _password.text,
        [
          for (final habit in starterHabits)
            if (_selection.contains(habit.id)) habit,
        ],
      );
      if (!mounted) return;
      if (registered) {
        widget.onRegistered(profile);
      } else {
        setState(() => _error = 'Este usuário já está cadastrado.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Não foi possível salvar o cadastro.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _validateAge(String? value) {
    final age = int.tryParse(value?.trim() ?? '');
    return age == null || age < 1 || age > 120
        ? 'Informe uma idade de 1 a 120.'
        : null;
  }

  Future<void> _chooseCountry() async {
    final country = await showDialog<String>(
      context: context,
      builder: (context) => const CountryPicker(),
    );
    if (mounted && country != null) _country.text = country;
  }

  @override
  Widget build(BuildContext context) {
    return AccessPage(
      title: 'Criar uma conta',
      description: 'O perfil e os hábitos ficam salvos neste dispositivo.',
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
              decoration: InputDecoration(
                labelText: 'País',
                suffixIcon: IconButton(
                  tooltip: 'Escolher país',
                  icon: const Icon(Icons.arrow_drop_down),
                  onPressed: _saving ? null : _chooseCountry,
                ),
              ),
              validator: requiredField,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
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
            Text(
              'Hábitos iniciais (opcional)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final habit in starterHabits)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(Icons.circle, color: habit.color, size: 12),
                title: Text(habit.title),
                value: _selection.contains(habit.id),
                onChanged: _saving
                    ? null
                    : (selected) => setState(() {
                        if (selected == true) {
                          _selection.add(habit.id);
                        } else {
                          _selection.remove(habit.id);
                        }
                      }),
              ),
            if (_error case final error?)
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _register,
              child: Text(_saving ? 'Salvando…' : 'Cadastrar'),
            ),
            if (widget.onBack != null)
              TextButton(
                onPressed: _saving ? null : widget.onBack,
                child: const Text('Já tenho conta'),
              ),
          ],
        ),
      ),
    );
  }
}
