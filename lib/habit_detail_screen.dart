import 'package:material_ui/material_ui.dart';

import 'habit.dart';

class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({
    super.key,
    required this.habit,
    required this.completed,
  });

  final Habit habit;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).textTheme;
    final navigator = Navigator.of(context);

    // A rota recebe o hábito selecionado e devolve a decisão de conclusão.
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhe do hábito')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  elevation: 0,
                  semanticContainer: false,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.circle, color: habit.color, size: 22),
                        const SizedBox(height: 12),
                        Semantics(
                          header: true,
                          child: Text(
                            habit.title,
                            style: typography.headlineMedium,
                          ),
                        ),
                        if (habit.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(habit.description, style: typography.bodyLarge),
                        ],
                        const SizedBox(height: 16),
                        const Text('Frequência diária'),
                        const SizedBox(height: 4),
                        Text(
                          completed ? 'Concluído hoje' : 'Pendente hoje',
                          style: typography.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => navigator.pop(!completed),
                  child: Text(
                    completed ? 'Desmarcar conclusão' : 'Concluir hoje',
                  ),
                ),
                TextButton(
                  onPressed: () => navigator.pop(),
                  child: const Text('Voltar para Hoje'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
