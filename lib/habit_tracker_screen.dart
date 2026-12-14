import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'add_habit_screen.dart';
import 'habit.dart';
import 'habit_detail_screen.dart';
import 'personal_info_screen.dart';
import 'profile.dart';
import 'reminders.dart';
import 'reports_screen.dart';
import 'ritmo_storage.dart';
import 'ritmo_theme.dart';
import 'settings_drawer.dart';
import 'settings_screens.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({
    super.key,
    required this.profile,
    required this.storage,
    required this.onProfileChanged,
    required this.onSignOut,
  });

  final Profile profile;
  final RitmoStorage storage;
  final ValueChanged<Profile> onProfileChanged;
  final Future<void> Function() onSignOut;

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  Routine? _routine;
  bool _loadFailed = false;
  bool _leaving = false;
  DateTime _today = DateUtils.dateOnly(DateTime.now());
  Timer? _midnight;
  var _nextId = 0;
  late final _reminders = Reminders(widget.storage);

  List<Habit> get _habits => _routine!.habits;
  Map<String, Set<int>> get _completions => _routine!.completions;

  @override
  void initState() {
    super.initState();
    _load();
    _scheduleNewDay();
  }

  Future<void> _load() async {
    try {
      final routine = await widget.storage.loadRoutine(widget.profile);
      if (!mounted) return;
      for (final habit in routine.habits) {
        if (habit.id >= _nextId) _nextId = habit.id + 1;
      }
      setState(() => _routine = routine);
      await _restoreReminders();
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _restoreReminders() async {
    try {
      await _reminders.restore(widget.profile.storageId, List.of(_habits));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revise os lembretes em Notificações.')),
      );
    }
  }

  Future<void> _save() async {
    try {
      await widget.storage.saveRoutine(widget.profile.storageId, _routine!);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Não foi possível salvar a rotina.'),
          action: SnackBarAction(label: 'Tentar novamente', onPressed: _save),
        ),
      );
    }
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    try {
      final routine = _routine;
      if (routine != null) {
        await widget.storage.saveRoutine(widget.profile.storageId, routine);
      }
      await _reminders.stop();
      try {
        await widget.onSignOut();
      } catch (_) {
        if (_routine != null) await _restoreReminders();
        rethrow;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível sair. Tente novamente.'),
          ),
        );
      }
    } finally {
      _leaving = false;
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text(
          'Você poderá entrar novamente para acessar sua rotina.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await _leave();
  }

  Future<void> _openProfile() async {
    final profile = await Navigator.of(context).push<Profile>(
      MaterialPageRoute(
        builder: (_) => PersonalInfoScreen(
          profile: widget.profile,
          storage: widget.storage,
        ),
      ),
    );
    if (!mounted || profile == null) return;
    widget.onProfileChanged(profile);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Perfil atualizado.')));
  }

  @override
  void dispose() {
    _midnight?.cancel();
    super.dispose();
  }

  // A virada do dia só muda o filtro de Hoje. O histórico permanece na rotina.
  void _scheduleNewDay() {
    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(nextDay.difference(now), () {
      setState(() => _today = DateUtils.dateOnly(DateTime.now()));
      _scheduleNewDay();
    });
  }

  void _mark(Habit habit, bool completed) {
    setState(() {
      _today = DateUtils.dateOnly(DateTime.now());
      final day = localDay(_today);
      if (completed) {
        _completions.putIfAbsent(day, () => {}).add(habit.id);
      } else {
        _completions[day]?.remove(habit.id);
        if (_completions[day]?.isEmpty ?? false) _completions.remove(day);
      }
    });
    _save();
  }

  // As duas rotas trabalham sobre a mesma lista mantida em Hoje.
  void _openConfiguration() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => AddHabitScreen(
          habits: _habits,
          onAdd: (title, description, color) {
            setState(
              () => _habits.add(
                Habit(
                  id: _nextId++,
                  title: title,
                  description: description,
                  color: color,
                ),
              ),
            );
            _save();
          },
          onRemove: (habit) {
            setState(() {
              _habits.remove(habit);
              _completions.removeWhere((_, done) {
                done.remove(habit.id);
                return done.isEmpty;
              });
            });
            _save();
            _restoreReminders();
          },
        ),
      ),
    );
  }

  Future<void> _openDetail(Habit habit, bool completed) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            HabitDetailScreen(habit: habit, completed: completed),
      ),
    );
    if (mounted && result != null) _mark(habit, result);
  }

  Widget _habitRow(Habit habit, bool completed) {
    final tile = ListTile(
      leading: Checkbox(
        value: completed,
        semanticLabel: completed
            ? 'Desmarcar ${habit.title}'
            : 'Concluir ${habit.title}',
        onChanged: (value) => _mark(habit, value ?? false),
      ),
      title: Row(
        children: [
          Icon(Icons.circle, color: habit.color, size: 10),
          const SizedBox(width: 8),
          Expanded(child: Text(habit.title)),
        ],
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _openDetail(habit, completed),
    );
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: completed
          ? tile
          : Dismissible(
              key: ValueKey(habit.id),
              direction: DismissDirection.startToEnd,
              background: const ColoredBox(
                color: ritmoBlue,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Icon(Icons.check_rounded, color: Colors.white),
                  ),
                ),
              ),
              onDismissed: (_) => _mark(habit, true),
              child: tile,
            ),
    );
  }

  List<Widget> _section(
    String title,
    List<Habit> items,
    String empty,
    bool done,
  ) {
    return [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      const SizedBox(height: 10),
      if (items.isEmpty)
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          child: Padding(padding: const EdgeInsets.all(16), child: Text(empty)),
        )
      else
        for (final item in items) _habitRow(item, done),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_routine == null) {
      return _loadFailed
          ? AccessPage(
              title: 'Não foi possível carregar a rotina',
              description:
                  'Verifique se o armazenamento local está disponível.',
              form: Column(
                children: [
                  FilledButton(
                    onPressed: () {
                      setState(() => _loadFailed = false);
                      _load();
                    },
                    child: const Text('Tentar novamente'),
                  ),
                  TextButton(
                    onPressed: _leave,
                    child: const Text('Sair da conta'),
                  ),
                ],
              ),
            )
          : const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final typography = Theme.of(context).textTheme;
    final checked = _completions[localDay(_today)] ?? const <int>{};
    final pending = _habits
        .where((habit) => !checked.contains(habit.id))
        .toList();
    final completed = _habits
        .where((habit) => checked.contains(habit.id))
        .toList();
    final progress = _habits.isEmpty ? 0.0 : completed.length / _habits.length;
    final date = MaterialLocalizations.of(context).formatFullDate(_today);

    // O painel reúne a saudação, o progresso e as duas listas do dia.
    return Scaffold(
      drawer: SettingsDrawer(
        profile: widget.profile,
        openHabits: _openConfiguration,
        openProfile: _openProfile,
        openReports: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => ReportsScreen(today: _today, routine: _routine!),
          ),
        ),
        openNotifications: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => NotificationSettings(
              accountId: widget.profile.storageId,
              habits: List.of(_habits),
              reminders: _reminders,
            ),
          ),
        ),
        signOut: _confirmSignOut,
      ),
      appBar: AppBar(title: const RitmoWordmark(), centerTitle: false),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 106),
              children: [
                Text(date, style: typography.labelLarge),
                const SizedBox(height: 5),
                Semantics(
                  header: true,
                  child: Text(
                    'Olá, ${widget.profile.firstName}!',
                    style: typography.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xffe4ecff),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Seu progresso de hoje',
                        style: typography.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${completed.length} de ${_habits.length} hábitos concluídos',
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progress,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                ..._section(
                  'Para fazer hoje',
                  pending,
                  _habits.isEmpty
                      ? 'Use o botão + Novo hábito para começar.'
                      : 'Você concluiu todos os hábitos de hoje.',
                  false,
                ),
                const SizedBox(height: 22),
                ..._section(
                  'Concluídos',
                  completed,
                  'Marque a caixa ou deslize um hábito para a direita para concluí-lo.',
                  true,
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openConfiguration,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Novo hábito'),
      ),
    );
  }
}
