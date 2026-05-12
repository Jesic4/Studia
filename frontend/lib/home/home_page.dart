import 'package:flutter/material.dart';
import 'package:frontend/profile/profile_page.dart';
import 'package:frontend/stats/stats_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_content.dart'; 
import 'add_task_page.dart'; 
import 'task_item.dart';
import 'persona_item.dart';
import 'package:frontend/persona/persona_page.dart';

class HomePage extends StatefulWidget {
  final String userName;
  const HomePage({Key? key, required this.userName}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentNavIndex = 0;
  List<TaskItem> _myTasks = [];
  
  List<PersonaItem> _myPersonas = [
    PersonaItem(label: 'Focused Girl', emoji: '🎀', activeColor: const Color(0xFFFFCBE1)),
    PersonaItem(label: 'Study Mode', emoji: '📚', activeColor: const Color(0xFFCDE8FC)),
    PersonaItem(label: 'Chill Vibes', emoji: '✨', activeColor: const Color(0xFFFFF4B3)),
    PersonaItem(label: 'Power Hour', emoji: '💪', activeColor: const Color(0xFFFFCBE1)),
  ];

  void _deleteTask(TaskItem task) => setState(() => _myTasks.remove(task));

  void _markAsDone(TaskItem task) {
    setState(() {
      task.isCompleted = true;
    });

    OverlayState? overlayState = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 10,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFC8E6C9), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Task marked as done! 🎉',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF1B5E20),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlayState.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), () => overlayEntry.remove());
  }

  void _editTask(TaskItem task) async {
    final int index = _myTasks.indexOf(task);
    final updatedTask = await Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => AddTaskPage(taskToEdit: task, personas: _myPersonas))
    );
    if (updatedTask != null && updatedTask is TaskItem) {
      setState(() => _myTasks[index] = updatedTask);
    }
  }

  void _editPersona(PersonaItem old, PersonaItem updated) {
    final int index = _myPersonas.indexOf(old);
    setState(() {
      _myPersonas[index] = updated;
      for (int i = 0; i < _myTasks.length; i++) {
        if (_myTasks[i].persona.label == old.label) {
          _myTasks[i] = TaskItem(
            title: _myTasks[i].title,
            description: _myTasks[i].description,
            deadline: _myTasks[i].deadline,
            persona: updated,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeContent(
        name: widget.userName,
        tasks: _myTasks, 
        personas: _myPersonas,
        onDelete: _deleteTask, 
        onDone: _markAsDone, 
        onEdit: _editTask
      ),      
      PersonaPage(
        tasks: _myTasks,
        personas: _myPersonas,
        onAddPersona: (p) => setState(() => _myPersonas.add(p)),
        onDeletePersona: (p) => setState(() => _myPersonas.remove(p)),
        onEditPersona: _editPersona,
      ),
      StatsPage(
        tasks: _myTasks, 
        personas: _myPersonas),
      ProfilePage(initialName: widget.userName),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF2F6), 
      body: SafeArea(child: pages[_currentNavIndex]),
      floatingActionButton: _currentNavIndex == 0
          ? FloatingActionButton(
              onPressed: () async {
                final newTask = await Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => AddTaskPage(personas: _myPersonas))
                );
                if (newTask != null && newTask is TaskItem) {
                  setState(() => _myTasks.add(newTask));
                }
              },
              backgroundColor: const Color(0xFFFFCBE1),
              elevation: 2,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: Colors.black87, size: 28),
            )
          : null,
      bottomNavigationBar: _buildCustomBottomNav(),
    );
  }

  Widget _buildCustomBottomNav() => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white, 
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))]
    ),
    child: SafeArea(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly, 
        children: [
          _buildNavItem(0, Icons.home_outlined, 'Home'), 
          _buildNavItem(1, Icons.people_outline, 'Personas'), 
          _buildNavItem(2, Icons.bar_chart_outlined, 'Stats'), 
          _buildNavItem(3, Icons.person_outline, 'Profile')
        ]
      )
    ),
  );

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _currentNavIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentNavIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFCBE1) : Colors.transparent, 
          borderRadius: BorderRadius.circular(20)
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, 
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF2D2D2D) : Colors.grey.shade500, size: 26), 
            const SizedBox(height: 4), 
            Text(
              label, 
              style: GoogleFonts.inter(
                color: isSelected ? const Color(0xFF2D2D2D) : Colors.grey.shade500, 
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600, 
                fontSize: 12
              )
            )
          ]
        ),
      ),
    );
  }
}