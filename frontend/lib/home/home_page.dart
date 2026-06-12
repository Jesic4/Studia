import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 
//import 'package:frontend/profile/profile_page.dart';
import 'package:frontend/stats/stats_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_content.dart'; 
import 'add_task_page.dart'; 
import 'task_item.dart';
import 'persona_item.dart';
import 'package:frontend/persona/persona_page.dart';

final supabase = Supabase.instance.client;

class HomePage extends StatefulWidget {
  final String userName;
  const HomePage({Key? key, this.userName = ''}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentNavIndex = 0;
  String _displayName = 'Student';
  List<TaskItem> _myTasks = [];
  
  List<PersonaItem> _myPersonas = [];
  bool _isLoadingPersonas = true; 

  @override
  void initState() {
    super.initState();
    _fetchUserName();
    _fetchPersonas(); 
  }

  void _fetchUserName() {
    final user = supabase.auth.currentUser;
    final metadataName = user?.userMetadata?['nickname'] as String?;

    setState(() {
      if (widget.userName.isNotEmpty) {
        _displayName = widget.userName;
      } else if (metadataName != null && metadataName.isNotEmpty) {
        _displayName = metadataName;
      }
    });
  }

  Future<void> _fetchTasks() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('tasks')
          .select()
          .eq('user_id', user.id);

      final loadedTasks = response
          .map((data) => TaskItem.fromJson(data, _myPersonas))
          .toList();

      setState(() {
        _myTasks = loadedTasks;
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> _fetchPersonas() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('personas')
          .select()
          .eq('user_id', user.id); 

      final List<PersonaItem> loadedPersonas = response
          .map((data) => PersonaItem.fromJson(data))
          .toList();

      if (loadedPersonas.isEmpty) {
        final defaultPersona = PersonaItem(
          label: 'Study Mode',
          emoji: '📚',
          activeColor: const Color(0xFFCDE8FC),
        );
        
        await _addPersonaToDB(defaultPersona);
      } else {
        _myPersonas = loadedPersonas;
      }

      await _fetchTasks();

      setState(() => _isLoadingPersonas = false);
    } catch (e) {
      print(e);
      setState(() => _isLoadingPersonas = false);
    }
  }

  Future<void> _addPersonaToDB(PersonaItem newPersona) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final dataToInsert = newPersona.toJson();
      dataToInsert['user_id'] = user.id;

      final response = await supabase
          .from('personas')
          .insert(dataToInsert)
          .select()
          .single();

      setState(() {
        _myPersonas.add(PersonaItem.fromJson(response));
      });
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save persona: $e')),
      );
    }
  }

  Future<void> _deletePersonaFromDB(PersonaItem persona) async {
    if (persona.id == null) return; 

    try {
      await supabase.from('personas').delete().eq('id', persona.id!);
      
      setState(() {
        _myPersonas.removeWhere((p) => p.id == persona.id);
        _myTasks.removeWhere((t) => t.persona.id == persona.id); 
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete persona: $e')),
      );
    }
  }

  Future<void> _deleteTask(TaskItem task) async {
    if (task.id == null) return;
    try {
      await supabase.from('tasks').delete().eq('id', task.id!);
      setState(() => _myTasks.remove(task));
    } catch (e) {
      print(e);
    }
  }

  Future<void> _markAsDone(TaskItem task) async {
    if (task.id == null) return;
    try {
      await supabase.from('tasks').update({'status': true}).eq('id', task.id!);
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
    } catch (e) {
      print(e);
    }
  }

  Future<void> _editTask(TaskItem task) async {
    final int index = _myTasks.indexOf(task);
    final updatedTask = await Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => AddTaskPage(taskToEdit: task, personas: _myPersonas))
    );

    if (updatedTask != null && updatedTask is TaskItem && task.id != null) {
      try {
        final dataToUpdate = updatedTask.toJson();
        final response = await supabase
            .from('tasks')
            .update(dataToUpdate)
            .eq('id', task.id!)
            .select()
            .single();

        setState(() => _myTasks[index] = TaskItem.fromJson(response, _myPersonas));
      } catch (e) {
        print(e);
      }
    }
  }

  Future<void> _editPersona(PersonaItem old, PersonaItem updated) async {
    if (old.id == null) return;
    try {
      final data = updated.toJson();
      final response = await supabase
          .from('personas')
          .update(data)
          .eq('id', old.id!)
          .select()
          .single();

      final int index = _myPersonas.indexOf(old);
      final updatedPersona = PersonaItem.fromJson(response);

      setState(() {
        _myPersonas[index] = updatedPersona;
        for (int i = 0; i < _myTasks.length; i++) {
          if (_myTasks[i].persona.id == old.id) {
            _myTasks[i] = TaskItem(
              id: _myTasks[i].id,
              title: _myTasks[i].title,
              description: _myTasks[i].description,
              deadline: _myTasks[i].deadline,
              persona: updatedPersona,
              isCompleted: _myTasks[i].isCompleted,
            );
          }
        }
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _isLoadingPersonas 
        ? const Center(child: CircularProgressIndicator())
        : HomeContent(
            name: _displayName,
            tasks: _myTasks, 
            personas: _myPersonas,
            onDelete: _deleteTask, 
            onDone: _markAsDone, 
            onEdit: _editTask
          ),      
      PersonaPage(
        tasks: _myTasks,
        personas: _myPersonas,
        onAddPersona: _addPersonaToDB, 
        onDeletePersona: _deletePersonaFromDB, 
        onEditPersona: _editPersona,
      ),
      StatsPage(tasks: _myTasks, personas: _myPersonas),
      //ProfilePage(initialName: _displayName),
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
                  try {
                    final user = supabase.auth.currentUser;
                    if (user == null) return;

                    final dataToInsert = newTask.toJson();
                    dataToInsert['user_id'] = user.id;

                    final response = await supabase
                        .from('tasks')
                        .insert(dataToInsert)
                        .select()
                        .single();

                    setState(() => _myTasks.add(TaskItem.fromJson(response, _myPersonas)));
                  } catch (e) {
                    print(e);
                  }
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
          //_buildNavItem(3, Icons.person_outline, 'Profile')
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