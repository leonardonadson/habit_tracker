import 'package:material_ui/material_ui.dart';

import 'habit.dart';
import 'ritmo_storage.dart';
import 'settings_page.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.today, required this.routine});

  final DateTime today;
  final Routine routine;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _horizontal = ScrollController();
  static const _days = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  DataCell _statusCell(Habit habit, DateTime date, String dateLabel) {
    final future = date.isAfter(widget.today);
    final done =
        widget.routine.completions[localDay(date)]?.contains(habit.id) ?? false;
    final status = future
        ? 'Data futura'
        : (done ? 'Concluído' : 'Sem registro');
    final icon = done && !future ? Icons.check_circle_outline : Icons.remove;
    final colors = Theme.of(context).colorScheme;

    return DataCell(
      Center(
        child: Tooltip(
          message: '${habit.title} · $dateLabel · $status',
          child: Icon(
            icon,
            size: 20,
            color: done && !future ? colors.primary : colors.outline,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calendar = MaterialLocalizations.of(context);
    final today = widget.today;
    final start = today.day - today.weekday + DateTime.monday;
    final week = [
      for (var day = 0; day < 7; day++)
        DateTime(today.year, today.month, start + day),
    ];
    final completed = widget.routine.completions;
    final total = week.fold<int>(
      0,
      (sum, date) => sum + (completed[localDay(date)]?.length ?? 0),
    );
    final habits = widget.routine.habits;

    return SettingsPage(
      title: 'Relatórios',
      children: [
        Text(
          'Hábitos da semana',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(
          '${calendar.formatShortDate(week.first)} a ${calendar.formatShortDate(week.last)}',
        ),
        Text('$total ${total == 1 ? 'conclusão' : 'conclusões'}'),
        const SizedBox(height: 18),
        if (habits.isEmpty)
          const Text('Adicione um hábito para acompanhar suas conclusões aqui.')
        else ...[
          const Text('✓ Concluído  ·  — Sem registro'),
          const SizedBox(height: 8),
          Scrollbar(
            controller: _horizontal,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 12),
              child: DataTable(
                horizontalMargin: 10,
                columnSpacing: 14,
                dataRowMinHeight: 44,
                dataRowMaxHeight: 64,
                columns: [
                  const DataColumn(label: Text('Hábito')),
                  for (final (index, date) in week.indexed)
                    DataColumn(
                      label: Tooltip(
                        message: calendar.formatFullDate(date),
                        child: Text('${_days[index]} ${date.day}'),
                      ),
                    ),
                ],
                rows: [
                  for (final habit in habits)
                    DataRow(
                      cells: [
                        DataCell(
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 140),
                            child: Tooltip(
                              message: habit.title,
                              child: Text(
                                habit.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                        for (final date in week)
                          _statusCell(
                            habit,
                            date,
                            calendar.formatFullDate(date),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
