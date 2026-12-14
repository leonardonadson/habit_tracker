import 'package:material_ui/material_ui.dart';

import 'ritmo_storage.dart';
import 'settings_page.dart';

class NotificationSettings extends StatefulWidget {
  const NotificationSettings({
    super.key,
    required this.accountId,
    required this.storage,
  });

  final String accountId;
  final RitmoStorage storage;

  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  late Future<ReminderPreference> _preferences = widget.storage.loadReminder(
    widget.accountId,
  );

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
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
                        widget.accountId,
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
                  widget.storage.saveReminder(widget.accountId, value),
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
