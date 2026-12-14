import 'package:material_ui/material_ui.dart';

import 'habit.dart';
import 'reminders.dart';
import 'ritmo_storage.dart';
import 'settings_page.dart';

class NotificationSettings extends StatefulWidget {
  const NotificationSettings({
    super.key,
    required this.accountId,
    required this.habits,
    required this.reminders,
  });

  final String accountId;
  final List<Habit> habits;
  final Reminders reminders;

  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  late Future<ReminderPreference> _preferences = widget.reminders.storage
      .loadReminder(widget.accountId);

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
                      () => _preferences = widget.reminders.storage
                          .loadReminder(widget.accountId),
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
              habits: widget.habits,
              onSave: (value) =>
                  widget.reminders.save(widget.accountId, value, widget.habits),
              onTest: widget.reminders.test,
            );
          },
        ),
      ],
    );
  }
}

class _ReminderEditor extends StatefulWidget {
  const _ReminderEditor({
    required this.preference,
    required this.habits,
    required this.onSave,
    required this.onTest,
  });

  final ReminderPreference preference;
  final List<Habit> habits;
  final Future<void> Function(ReminderPreference) onSave;
  final Future<void> Function() onTest;

  @override
  State<_ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends State<_ReminderEditor> {
  late bool _enabled = widget.preference.enabled;
  late final _habitIds = Set<int>.of(
    widget.preference.habitIds ?? widget.habits.map((habit) => habit.id),
  );
  late final _minutes = List.of(widget.preference.minutes);
  bool _saving = false;
  String _feedback = '';

  static const _periods = ['Manhã', 'Tarde', 'Noite'];
  static const _startHours = [0, 12, 18, 24];
  static const _defaultHours = [8, 14, 19];

  TimeOfDay _time(int minute) =>
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60);

  Future<void> _pickTime(int slot) async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time(_minutes[slot] ?? _defaultHours[slot] * 60),
    );
    if (!mounted || time == null) return;
    setState(() {
      if (time.hour < _startHours[slot] || time.hour >= _startHours[slot + 1]) {
        _feedback =
            'Escolha um horário dentro do período ${_periods[slot].toLowerCase()}.';
        return;
      }
      _minutes[slot] = time.hour * 60 + time.minute;
      _feedback = '';
    });
  }

  Future<void> _save() async {
    if (_enabled && (_habitIds.isEmpty || _minutes.whereType<int>().isEmpty)) {
      setState(
        () => _feedback = 'Selecione pelo menos um hábito e um horário.',
      );
      return;
    }
    await _run(
      () => widget.onSave(
        ReminderPreference(
          enabled: _enabled,
          habitIds: Set.of(_habitIds),
          minutes: List.of(_minutes),
        ),
      ),
      _enabled ? 'Lembretes agendados.' : 'Lembretes desativados.',
      'Não foi possível atualizar os lembretes.',
    );
  }

  Future<void> _run(
    Future<void> Function() action,
    String success,
    String failure,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    String message;
    try {
      await action();
      message = success;
    } on ReminderPermissionDenied {
      message = 'Permita notificações nas configurações do navegador ou do dispositivo.';
    } catch (_) {
      message = failure;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _feedback = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Ativar lembretes'),
          value: _enabled,
          onChanged: _saving
              ? null
              : (value) => setState(() {
                  _enabled = value;
                  _feedback = '';
                }),
        ),
        const Divider(),
        Text('Hábitos', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (widget.habits.isEmpty)
          const Text('Crie um hábito para agendar lembretes.'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final habit in widget.habits)
              FilterChip(
                label: Text(habit.title),
                selected: _habitIds.contains(habit.id),
                onSelected: _saving
                    ? null
                    : (selected) => setState(() {
                        if (selected) {
                          _habitIds.add(habit.id);
                        } else {
                          _habitIds.remove(habit.id);
                        }
                        _feedback = '';
                      }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(),
        Text(
          'Horários diários',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final (slot, period) in _periods.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule_outlined),
            title: Text(period),
            subtitle: Text(
              _minutes[slot] == null
                  ? 'Sem lembrete'
                  : _time(_minutes[slot]!).format(context),
            ),
            onTap: _saving ? null : () => _pickTime(slot),
            trailing: _minutes[slot] == null
                ? null
                : IconButton(
                    tooltip: 'Remover horário da ${period.toLowerCase()}',
                    onPressed: _saving
                        ? null
                        : () => setState(() {
                            _minutes[slot] = null;
                            _feedback = '';
                          }),
                    icon: const Icon(Icons.close),
                  ),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Salvar lembretes'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _saving
              ? null
              : () => _run(
                  widget.onTest,
                  'Notificação de teste enviada.',
                  'Não foi possível enviar a notificação de teste.',
                ),
          icon: const Icon(Icons.notifications_outlined),
          label: const Text('Enviar notificação de teste'),
        ),
        if (_feedback.isNotEmpty) ...[
          const SizedBox(height: 12),
          Semantics(liveRegion: true, child: Text(_feedback)),
        ],
      ],
    );
  }
}
