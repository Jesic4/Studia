import 'package:flutter/material.dart';
import 'package:frontend/screens/splash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:frontend/main.dart'; 
import 'persona_item.dart';
import 'task_item.dart';

class HomeContent extends StatefulWidget {
  final String name;
  final List<TaskItem> tasks;
  final List<PersonaItem> personas;
  final Function(TaskItem) onDelete;
  final Function(TaskItem) onDone;
  final Function(TaskItem) onEdit;

  const HomeContent({
    Key? key,
    required this.name,
    required this.tasks,
    required this.personas,
    required this.onDelete,
    required this.onDone,
    required this.onEdit,
  }) : super(key: key);

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  int _selectedCategoryIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (_selectedCategoryIndex >= widget.personas.length) {
      _selectedCategoryIndex = 0;
    }

    PersonaItem selectedPersona = widget.personas.isNotEmpty 
        ? widget.personas[_selectedCategoryIndex]
        : PersonaItem(label: 'None', emoji: '❓', activeColor: Colors.grey);

    List<TaskItem> filteredTasks = widget.tasks
        .where((task) => task.persona.label == selectedPersona.label)
        .toList();

    filteredTasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      DateTime parseDate(String dateStr) {
        if (dateStr == 'No Date' || dateStr.isEmpty) return DateTime(2100);
        try {
          List<String> parts = dateStr.split('/');
          if (parts.length == 3) {
            return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          }
        } catch (e) {}
        return DateTime(2100);
      }
      return parseDate(a.deadline).compareTo(parseDate(b.deadline));
    });

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        'Hi, ${widget.name}',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2D2D2D),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Let's finish our task together!",
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: const Color(0xFF7A7A7A),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () async {
                      await Supabase.instance.client.auth.signOut();
                      if (mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const Splash()),
                          (route) => false,
                        );
                      }
                    },
                    icon: const Icon(Icons.logout, color: Color(0xFFFF5C5C), size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: List.generate(widget.personas.length, (index) {
                  final category = widget.personas[index];
                  final isSelected = _selectedCategoryIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCategoryIndex = index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? category.activeColor : Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: isSelected ? null : Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              category.emoji, 
                              style: const TextStyle(
                                fontSize: 14, 
                                fontFamily: 'Segoe UI Emoji', 
                                fontFamilyFallback: ['Noto Color Emoji', 'Apple Color Emoji']
                              )
                            ),
                            const SizedBox(width: 6),
                            Text(
                              category.label,
                              style: GoogleFonts.inter(
                                color: const Color(0xFF2D2D2D),
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            Divider(color: Colors.grey.shade200, thickness: 1),
            const SizedBox(height: 10),
            if (filteredTasks.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 60.0, left: 40.0, right: 40.0),
                child: Center(
                  child: Text(
                    "No tasks yet. Even your lazy persona is bored.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: const Color(0xFF7A7A7A),
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                ),
              )
            else
              Column(
                children: filteredTasks.map((task) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0, left: 20.0, right: 20.0),
                    child: TaskCardWidget(
                      task: task,
                      onDelete: () => widget.onDelete(task),
                      onDone: () => widget.onDone(task),
                      onEdit: () => widget.onEdit(task),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class TaskCardWidget extends StatefulWidget {
  final TaskItem task;
  final VoidCallback onDelete;
  final VoidCallback onDone;
  final VoidCallback onEdit;

  const TaskCardWidget({
    Key? key,
    required this.task,
    required this.onDelete,
    required this.onDone,
    required this.onEdit,
  }) : super(key: key);

  @override
  State<TaskCardWidget> createState() => _TaskCardWidgetState();
}

class _TaskCardWidgetState extends State<TaskCardWidget> {
  bool _isCardExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _isCardExpanded = !_isCardExpanded),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.task.title,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: widget.task.isCompleted
                                ? Colors.grey.shade500
                                : const Color(0xFF2D2D2D),
                            decoration: widget.task.isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        _isCardExpanded ? Icons.expand_less : Icons.expand_more,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
                if (_isCardExpanded && widget.task.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.task.description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF7A7A7A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Divider(color: Colors.grey.shade200, thickness: 1),
                ],
                SizedBox(height: _isCardExpanded ? 16 : 12),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 18, color: Color(0xFF7A7A7A)),
                    const SizedBox(width: 6),
                    Text(
                      widget.task.deadline,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF7A7A7A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: widget.task.persona.activeColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.task.persona.emoji,
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'Segoe UI Emoji',
                              fontFamilyFallback: ['Noto Color Emoji', 'Apple Color Emoji'],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.task.persona.label,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2D2D2D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_isCardExpanded) ...[
                  const SizedBox(height: 16),
                  Divider(color: Colors.grey.shade200, thickness: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (!widget.task.isCompleted) ...[
                        _buildActionButton(
                          'Done',
                          Icons.check,
                          const Color(0xFFFFCBE1),
                          const Color(0xFF2D2D2D),
                          widget.onDone,
                        ),
                        const SizedBox(width: 8),
                        _buildActionButton(
                          'Edit',
                          Icons.edit_outlined,
                          const Color(0xFFCDE8FC),
                          const Color(0xFF2D2D2D),
                          widget.onEdit,
                        ),
                        const SizedBox(width: 8),
                      ],
                      _buildActionButton(
                        'Delete',
                        Icons.delete_outline,
                        const Color(0xFFFFF0F0),
                        const Color(0xFFD32F2F),
                        widget.onDelete,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color bgColor,
    Color textColor,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: textColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}