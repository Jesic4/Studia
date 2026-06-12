import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/home/persona_item.dart';
import 'package:frontend/home/task_item.dart';
import 'add_persona_page.dart';

class PersonaPage extends StatelessWidget {
  final List<TaskItem> tasks;
  final List<PersonaItem> personas;
  final Function(PersonaItem) onAddPersona;
  final Function(PersonaItem) onDeletePersona;
  final Function(PersonaItem, PersonaItem) onEditPersona;

  const PersonaPage({
    Key? key,
    required this.tasks,
    required this.personas,
    required this.onAddPersona,
    required this.onDeletePersona,
    required this.onEditPersona,
  }) : super(key: key);

  int _getTaskCount(String personaLabel) {
    return tasks.where((task) => task.persona.label == personaLabel).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2F6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Personas ',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2D2D2D),
                        ),
                      ),
                      const Text(
                        '🎭',
                        style: TextStyle(
                          fontSize: 32,
                          fontFamily: 'Segoe UI Emoji',
                          fontFamilyFallback: ['Apple Color Emoji', 'Noto Color Emoji'],
                        ),
                      ),
                    ],
                  ),
                  FloatingActionButton.small(
                    onPressed: () async {
                      final newPersona = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddPersonaPage()),
                      );
                      if (newPersona != null && newPersona is PersonaItem) {
                        onAddPersona(newPersona);
                      }
                    },
                    backgroundColor: const Color(0xFFFFCBE1),
                    elevation: 2,
                    child: const Icon(Icons.add, color: Colors.black87),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Expanded(
                child: ListView.builder(
                  itemCount: personas.length,
                  itemBuilder: (context, index) {
                    final persona = personas[index];
                    final count = _getTaskCount(persona.label);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
                        border: Border(left: BorderSide(color: persona.activeColor, width: 8)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            persona.emoji,
                            style: const TextStyle(
                              fontSize: 28,
                              fontFamily: 'Segoe UI Emoji',
                              fontFamilyFallback: ['Apple Color Emoji', 'Noto Color Emoji'],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(persona.label, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF2D2D2D))),
                                const SizedBox(height: 4),
                                Text('$count ${count <= 1 ? 'task' : 'tasks'}', style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF7A7A7A), fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20), 
                            onPressed: () async {
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => AddPersonaPage(personaToEdit: persona)),
                              );
                              if (updated != null && updated is PersonaItem) {
                                onEditPersona(persona, updated);
                              }
                            }, 
                            color: Colors.grey
                          ),
                          IconButton(icon: const Icon(Icons.delete_outline, size: 20), onPressed: () => onDeletePersona(persona), color: const Color(0xFFD32F2F)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}