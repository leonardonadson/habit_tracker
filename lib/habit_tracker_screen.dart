import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'add_habit_screen.dart';
import 'habit.dart';
import 'habit_detail_screen.dart';
import 'profile.dart';
import 'ritmo_theme.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({
    super.key,
    required this.profile,
    required this.onSignOut,
  });

  final Profile profile;
  final VoidCallback onSignOut;

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  final _habits = <Habit>[];
  final _completions = <DateTime, Set<int>>{};
  DateTime _today = DateUtils.dateOnly(DateTime.now());
  Timer? _midnight;
  var _nextId = 0;

  @override
  void initState() {
    super.initState();
    if (widget.profile.isDemo) {
      _habits.addAll([
        Habit(
          id: _nextId++,
          title: 'Ler 10 páginas',
          description: 'Reserve alguns minutos para ler, no horário que funcionar para você.',
          color: const Color(0xff7850ba),
        ),
        Habit(
          id: _nextId++,
          title: 'Caminhar por 20 minutos',
          description: 'Faça uma caminhada em um ritmo confortável.',
          color: const Color(0xff23805e),
        ),
        Habit(
          id: _nextId++,
          title: 'Beber um copo de água',
          description: 'Lembre-se de beber um copo de água ao acordar.',
          color: ritmoBlue,
        ),
      ]);
      _completions[_today] = {_habits.last.id};
    }
    _scheduleNewDay();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    super.dispose();
  }

  // As conclusões são reunidas pela data local durante a sessão.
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
      final done = _completions.putIfAbsent(_today, () => {});
      if (completed) {
        done.add(habit.id);
      } else {
        done.remove(habit.id);
      }
    });
  }

  // As duas rotas trabalham sobre a mesma lista mantida em Hoje.
  void _openConfiguration() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => AddHabitScreen(
          habits: _habits,
          onAdd: (title, description, color) => setState(() {
            _habits.add(
              Habit(
                id: _nextId++,
                title: title,
                description: description,
                color: color,
              ),
            );
          }),
          onRemove: (habit) => setState(() {
            _habits.remove(habit);
            for (final done in _completions.values) {
              done.remove(habit.id);
            }
          }),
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
    final typography = Theme.of(context).textTheme;
    final checked = _completions[_today] ?? const <int>{};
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
      appBar: AppBar(
        title: const RitmoWordmark(),
        centerTitle: false,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Conta',
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (option) {
              if (option == 'configurar') {
                _openConfiguration();
              } else {
                widget.onSignOut();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Text('@${widget.profile.username}'),
              ),
              const PopupMenuItem<String>(
                value: 'configurar',
                child: Text('Configurar hábitos'),
              ),
              const PopupMenuItem<String>(
                value: 'sair',
                child: Text('Sair da conta'),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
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
