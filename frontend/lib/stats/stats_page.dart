import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/home/persona_item.dart';
import 'package:frontend/home/task_item.dart';

class StatsPage extends StatelessWidget {
  final List<TaskItem> tasks;
  final List<PersonaItem> personas;

  const StatsPage({
    Key? key,
    required this.tasks,
    required this.personas,
  }) : super(key: key);

  int get totalTasks => tasks.length;
  int get doneTasks => tasks.where((t) => t.isCompleted).length;
  int get pendingTasks => totalTasks - doneTasks;
  double get completionRate => totalTasks == 0 ? 0.0 : doneTasks / totalTasks;

  PersonaItem? get mostUsedPersona {
    if (tasks.isEmpty) return null;
    Map<String, int> counts = {};
    for (var task in tasks) {
      counts[task.persona.label] = (counts[task.persona.label] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    var sortedKeys = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return personas.firstWhere((p) => p.label == sortedKeys.first, orElse: () => personas.first);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Your Study Stats ',
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                  const Text('📊', style: TextStyle(fontSize: 28)),
                ],
              ),
              const SizedBox(height: 25),
              _buildMostUsedCard(),
              const SizedBox(height: 20),
              _buildCompletionRateCard(),
              const SizedBox(height: 20),
              _buildTaskOverviewCard(),
              const SizedBox(height: 20),
              _buildPersonaBreakdownCard(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMostUsedCard() {
    final persona = mostUsedPersona;
    final int count = persona != null 
        ? tasks.where((t) => t.persona.label == persona.label).length 
        : 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: persona?.activeColor ?? const Color(0xFFFFCBE1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Most Used Persona",
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(persona?.emoji ?? '✨', style: const TextStyle(fontSize: 42)),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    persona?.label ?? 'No Tasks Yet',
                    style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: const Color(0xFF2D2D2D)),
                  ),
                  Text(
                    '$count ${count <= 1 ? 'task' : 'tasks'}',
                    style: GoogleFonts.inter(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.w500),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildCompletionRateCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Text("Completion Rate", style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54)),
          const SizedBox(height: 25),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: completionRate,
                  strokeWidth: 14,
                  backgroundColor: Colors.grey.shade100,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFCBE1)),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                children: [
                  Text("${(completionRate * 100).toInt()}%", style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: const Color(0xFF2D2D2D))),
                  Text("Complete", style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTaskOverviewCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Task Overview", style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(doneTasks.toString(), "Done"),
              _buildDivider(),
              _buildStatItem(pendingTasks.toString(), "Pending"),
              _buildDivider(),
              _buildStatItem(totalTasks.toString(), "Total"),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: const Color(0xFF2D2D2D))),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildDivider() => Container(height: 45, width: 1.5, color: Colors.grey.shade100);

  Widget _buildPersonaBreakdownCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Persona Breakdown", style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54)),
          const SizedBox(height: 24),
          ...personas.map((persona) {
            final personaTasks = tasks.where((t) => t.persona.label == persona.label).toList();
            final int completedCount = personaTasks.where((t) => t.isCompleted).length;
            final int totalInPersona = personaTasks.length;
            final double pPercent = totalInPersona == 0 ? 0 : completedCount / totalInPersona;

            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(persona.emoji, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Text(persona.label, style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15, color: const Color(0xFF2D2D2D))),
                        ],
                      ),
                      Text(
                        "$completedCount/$totalInPersona (${(pPercent * 100).toInt()}%)",
                        style: GoogleFonts.inter(color: Colors.grey.shade600, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: pPercent,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(persona.activeColor),
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(10),
                  )
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}