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
}
