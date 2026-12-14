import 'package:material_ui/material_ui.dart';

import 'country_picker.dart';
import 'profile.dart';
import 'ritmo_storage.dart';
import 'ritmo_theme.dart';

import 'settings_page.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({
    super.key,
    required this.profile,
    required this.storage,
  });

  final Profile profile;
  final RitmoStorage storage;

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _username = TextEditingController(text: widget.profile.username);
  late final _age = TextEditingController(text: widget.profile.age.toString());
  late final _country = TextEditingController(text: widget.profile.country);
  bool _saving = false;
  String? _error;
  String? _usernameError;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _age.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _chooseCountry() async {
    final country = await showDialog<String>(
      context: context,
      builder: (_) => const CountryPicker(),
    );
    if (mounted && country != null) _country.text = country;
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
      _usernameError = null;
    });
    final profile = widget.profile.copyWith(
      name: _name.text.trim(),
      username: _username.text.trim(),
      age: int.parse(_age.text.trim()),
      country: _country.text.trim(),
      accountId: widget.profile.storageId,
    );
    try {
      final saved = await widget.storage.saveProfile(profile);
      if (!mounted) return;
      if (saved) {
        Navigator.of(context).pop(profile);
      } else {
        setState(() {
          _saving = false;
          _usernameError = 'Este usuário já está em uso.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Não foi possível salvar o perfil.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final age = (int.tryParse(_age.text.trim()) ?? widget.profile.age).clamp(
      1,
      120,
    );
    return SettingsPage(
      title: 'Informações pessoais',
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                enabled: !_saving,
                validator: requiredField,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _username,
                enabled: !_saving,
                validator: requiredField,
                autocorrect: false,
                onChanged: (_) {
                  if (_usernameError != null) {
                    setState(() => _usernameError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Usuário',
                  prefixIcon: const Icon(Icons.alternate_email),
                  errorText: _usernameError,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _age,
                enabled: !_saving,
                validator: validateProfileAge,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Idade'),
              ),
              Semantics(
                label: 'Ajustar idade',
                child: Slider(
                  min: 1,
                  max: 120,
                  divisions: 119,
                  value: age.toDouble(),
                  label: '$age anos',
                  semanticFormatterCallback: (value) => '${value.round()} anos',
                  onChanged: _saving
                      ? null
                      : (value) => setState(
                          () => _age.text = value.round().toString(),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _country,
                enabled: !_saving,
                validator: requiredField,
                decoration: InputDecoration(
                  labelText: 'País',
                  suffixIcon: IconButton(
                    tooltip: 'Escolher país',
                    icon: const Icon(Icons.arrow_drop_down),
                    onPressed: _saving ? null : _chooseCountry,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (_error case final error?)
                Semantics(liveRegion: true, child: Text(error)),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Salvar perfil'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
