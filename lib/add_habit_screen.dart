import 'package:material_ui/material_ui.dart';

import 'habit.dart';
import 'ritmo_theme.dart';

const _habitColors = {
  'Azul': ritmoBlue,
  'Âmbar': Color(0xffcb7608),
  'Verde': Color(0xff23805e),
  'Violeta': Color(0xff7850ba),
  'Rosa': Color(0xffbc4869),
};

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({
    super.key,
    required this.habits,
    required this.onAdd,
    required this.onRemove,
  });

  final List<Habit> habits;
  final void Function(String title, String description, Color color) onAdd;
  final ValueChanged<Habit> onRemove;

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  Color _color = ritmoBlue;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _addHabit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      widget.onAdd(_title.text.trim(), _description.text.trim(), _color);
      _formKey.currentState!.reset();
      _title.clear();
      _description.clear();
      _color = ritmoBlue;
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Configurar hábitos')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Novo hábito', style: typography.headlineSmall),
                const SizedBox(height: 12),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _title,
                        maxLength: 70,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Nome do hábito',
                        ),
                        validator: requiredField,
                      ),
                      TextFormField(
                        controller: _description,
                        maxLength: 180,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Descrição (opcional)',
                        ),
                      ),
                      DropdownButtonFormField<Color>(
                        initialValue: ritmoBlue,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Cor'),
                        items: [
                          for (final entry in _habitColors.entries)
                            DropdownMenuItem(
                              value: entry.value,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.circle,
                                    color: entry.value,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(entry.key),
                                ],
                              ),
                            ),
                        ],
                        onChanged: (color) => _color = color ?? ritmoBlue,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _addHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Adicionar hábito'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text('Hábitos cadastrados', style: typography.titleLarge),
                const SizedBox(height: 8),
                if (widget.habits.isEmpty)
                  const Text('Adicione um hábito para começar sua rotina.'),
                // A lista inclui hábitos pendentes e concluídos da tela Hoje.
                for (final habit in widget.habits)
                  Card(
                    key: ValueKey(habit.id),
                    elevation: 0,
                    child: ListTile(
                      leading: Icon(Icons.circle, color: habit.color, size: 16),
                      title: Text(habit.title),
                      trailing: IconButton(
                        tooltip: 'Excluir ${habit.title}',
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: () => setState(() => widget.onRemove(habit)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
