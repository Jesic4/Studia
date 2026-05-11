import 'persona_item.dart';

class TaskItem {
  final String title;
  final String description;
  final String deadline;
  final PersonaItem persona;
  bool isCompleted;

  TaskItem({
    required this.title,
    required this.description,
    required this.deadline,
    required this.persona,
    this.isCompleted = false,
  });
}