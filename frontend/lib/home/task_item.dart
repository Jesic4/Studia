import 'package:flutter/material.dart';
import 'persona_item.dart';

class TaskItem {
  final String? id;
  final String title;
  final String description;
  final String deadline;
  final PersonaItem persona;
  bool isCompleted;

  TaskItem({
    this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.persona,
    this.isCompleted = false,
  });


  factory TaskItem.fromJson(Map<String, dynamic> json, List<PersonaItem> availablePersonas) {
    
    // 1. Cari obj Persona yg idny cocok sama persona_id dr database
    final personaId = json['persona_id'] as String?;
    final matchedPersona = availablePersonas.firstWhere(
      (p) => p.id == personaId,
      orElse: () => availablePersonas.isNotEmpty
          ? availablePersonas.first 
          : PersonaItem(label: 'Unknown', emoji: '❓', activeColor: Colors.grey),
    );

    // 2. Ubah format tanggal YYYY-MM-DD (db) back to DD/MM/YYYY (ui)
    String uiDeadline = 'No Date';
    if (json['deadline'] != null) {
      try {
        final parts = json['deadline'].toString().split('-'); 
        if (parts.length >= 3) {
          uiDeadline = '${parts[2]}/${parts[1]}/${parts[0]}'; 
        }
      } catch (_) {}
    }

    return TaskItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] ?? '',
      deadline: uiDeadline,
      persona: matchedPersona,
      isCompleted: json['status'] ?? false,
    );
  }

  // flutter->supabaaseee
  Map<String, dynamic> toJson() {
    
    String? dbDeadline;
    if (deadline != 'No Date' && deadline.isNotEmpty) {
      try {
        final parts = deadline.split('/'); 
        if (parts.length == 3) {
          dbDeadline = '${parts[2]}-${parts[1]}-${parts[0]}'; 
        }
      } catch (_) {}
    }

    return {
      'title': title,
      'description': description,
      'deadline': dbDeadline, 
      'status': isCompleted,
      'persona_id': persona.id, 
    };
  }
}