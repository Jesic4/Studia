import 'package:flutter/material.dart';

class PersonaItem {
  final String? id;
  final String label;
  final String emoji;
  final Color activeColor;

  PersonaItem({
    this.id, 
    required this.label,
    required this.emoji,
    required this.activeColor,
  });

  factory PersonaItem.fromJson(Map<String, dynamic> json) {
    Color parseColor(String colorString) {
      try {
        return Color(int.parse(colorString));
      } catch (e) {
        return const Color(0xFFFFCBE1); 
      }
    }

    return PersonaItem(
      id: json['id'] as String,
      label: json['name'] as String, 
      emoji: json['emoji'] as String,
      activeColor: parseColor(json['color'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': label,
      'emoji': emoji,
      'color': activeColor.value.toString(),
    };
  }
}