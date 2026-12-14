import 'package:material_ui/material_ui.dart';

import 'country_picker.dart';
import 'profile.dart';
import 'ritmo_storage.dart';
import 'ritmo_theme.dart';

class _SettingsPage extends StatelessWidget {
  const _SettingsPage({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileSettings extends StatefulWidget {
  const ProfileSettings({
    super.key,
    required this.profile,
    required this.storage,
  });

  final Profile profile;
  final RitmoStorage storage;

  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _age = TextEditingController(text: widget.profile.age.toString());
  late final _country = TextEditingController(text: widget.profile.country);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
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
    });
    final profile = Profile(
      name: _name.text.trim(),
      username: widget.profile.username,
      age: int.parse(_age.text.trim()),
      country: _country.text.trim(),
      isDemo: widget.profile.isDemo,
    );
    try {
      await widget.storage.saveProfile(profile);
      if (mounted) Navigator.of(context).pop(profile);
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
    return _SettingsPage(
      title: 'Informações pessoais',
      children: [
        Text(
          '@${widget.profile.username}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 18),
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
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _age,
                enabled: !_saving,
                validator: validateProfileAge,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Idade'),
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
              if (_error case final error?) Text(error),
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

class WeeklyReport extends StatelessWidget {
  const WeeklyReport({
    super.key,
    required this.today,
    required this.completions,
  });

  final DateTime today;
  final Map<String, Set<int>> completions;

  @override
  Widget build(BuildContext context) {
    final calendar = MaterialLocalizations.of(context);
    final start = today.day - (today.weekday - DateTime.monday);
    final week = [
      for (var offset = 0; offset < 7; offset++)
        DateTime(today.year, today.month, start + offset),
    ];
    final total = week.fold<int>(
      0,
      (sum, date) => sum + (completions[localDay(date)]?.length ?? 0),
    );
    return _SettingsPage(
      title: 'Relatórios',
      children: [
        Text('Esta semana', style: Theme.of(context).textTheme.headlineSmall),
        Text('$total ${total == 1 ? 'conclusão' : 'conclusões'}'),
        const SizedBox(height: 14),
        for (final date in week)
          ListTile(
            leading: Icon(
              date.isAfter(today)
                  ? Icons.event_outlined
                  : Icons.check_circle_outline,
            ),
            title: Text(calendar.formatFullDate(date)),
            trailing: Text(
              date.isAfter(today)
                  ? '—'
                  : '${completions[localDay(date)]?.length ?? 0}',
            ),
          ),
      ],
    );
  }
}

class NotificationSettings extends StatefulWidget {
  const NotificationSettings({
    super.key,
    required this.username,
    required this.storage,
  });

  final String username;
  final RitmoStorage storage;

  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  late Future<ReminderPreference> _preferences = widget.storage.loadReminder(
    widget.username,
  );

  @override
  Widget build(BuildContext context) {
    return _SettingsPage(
      title: 'Notificações',
      children: [
        FutureBuilder<ReminderPreference>(
          future: _preferences,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Column(
                children: [
                  const Text('Não foi possível abrir as preferências.'),
                  TextButton(
                    onPressed: () => setState(
                      () => _preferences = widget.storage.loadReminder(
                        widget.username,
                      ),
                    ),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              );
            }
            final preference = snapshot.data;
            if (preference == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return _ReminderEditor(
              preference: preference,
              onSave: (value) =>
                  widget.storage.saveReminder(widget.username, value),
            );
          },
        ),
      ],
    );
  }
}

class _ReminderEditor extends StatefulWidget {
  const _ReminderEditor({required this.preference, required this.onSave});

  final ReminderPreference preference;
  final Future<void> Function(ReminderPreference) onSave;

  @override
  State<_ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends State<_ReminderEditor> {
  late bool _enabled = widget.preference.enabled;
  late TimeOfDay _time = TimeOfDay(
    hour: widget.preference.minuteOfDay ~/ 60,
    minute: widget.preference.minuteOfDay % 60,
  );
  bool _saving = false;

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (mounted && time != null) setState(() => _time = time);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    String message;
    try {
      await widget.onSave(
        ReminderPreference(
          enabled: _enabled,
          minuteOfDay: _time.hour * 60 + _time.minute,
        ),
      );
      message = 'Preferência salva neste dispositivo.';
    } catch (_) {
      message = 'Não foi possível salvar a preferência.';
    }
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Escolha o horário da sua rotina. Esta tela salva a preferência no dispositivo.',
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Lembrete diário'),
          value: _enabled,
          onChanged: _saving
              ? null
              : (value) => setState(() => _enabled = value),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.schedule_outlined),
          title: const Text('Horário'),
          subtitle: Text(_time.format(context)),
          onTap: _saving ? null : _pickTime,
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Salvar preferência'),
        ),
      ],
    );
  }
}
