import 'package:material_ui/material_ui.dart';

class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.color,
    this.description = '',
  });

  final int id;
  final String title;
  final Color color;
  final String description;

  factory Habit.fromJson(Map<String, dynamic> values) => Habit(
    id: values['id'] as int,
    title: values['title'] as String,
    color: Color(values['color'] as int),
    description: values['description'] as String? ?? '',
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'color': color.toARGB32(),
    'description': description,
  };
}

const starterHabits = [
  Habit(
    id: 0,
    title: 'Ler 10 páginas',
    description:
        'Reserve alguns minutos para ler, no horário que funcionar para você.',
    color: Color(0xff7850ba),
  ),
  Habit(
    id: 1,
    title: 'Caminhar por 20 minutos',
    description: 'Faça uma caminhada em um ritmo confortável.',
    color: Color(0xff23805e),
  ),
  Habit(
    id: 2,
    title: 'Beber um copo de água',
    description: 'Lembre-se de beber um copo de água ao acordar.',
    color: Color(0xff2447c6),
  ),
];
