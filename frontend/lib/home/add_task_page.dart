import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'persona_item.dart'; 
import 'task_item.dart';

class AddTaskPage extends StatefulWidget {
  final TaskItem? taskToEdit;
  final List<PersonaItem> personas;

  const AddTaskPage({Key? key, this.taskToEdit, required this.personas}) : super(key: key);

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  int _selectedCategoryIndex = 0;
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _deadlineController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.taskToEdit?.title ?? '');
    _descController = TextEditingController(text: widget.taskToEdit?.description ?? '');
    _deadlineController = TextEditingController(text: widget.taskToEdit?.deadline ?? '');
    
    if (widget.taskToEdit != null) {
      _selectedCategoryIndex = widget.personas.indexWhere((c) => c.label == widget.taskToEdit!.persona.label);
      if (_selectedCategoryIndex == -1) _selectedCategoryIndex = 0;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    FocusScope.of(context).unfocus(); 
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), 
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFFFF78AB))),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _deadlineController.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF2F6), 
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.arrow_back, size: 28, color: Color(0xFF2D2D2D)),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          widget.taskToEdit == null ? 'Add task' : 'Edit task',
                          style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: const Color(0xFF2D2D2D)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    _buildLabel('Title *'),
                    _buildTextField(hintText: 'What do you need to do?', controller: _titleController),
                    const SizedBox(height: 20),
                    _buildLabel('Description'),
                    _buildTextField(hintText: 'Add more details...', maxLines: 4, controller: _descController),
                    const SizedBox(height: 20),
                    _buildLabel('Deadline *'),
                    GestureDetector(
                      onTap: () => _selectDate(context),
                      child: AbsorbPointer(child: _buildTextField(hintText: 'dd/mm/yyyy', controller: _deadlineController)),
                    ),
                    const SizedBox(height: 24),
                    _buildLabel('Personas *'),
                    Wrap(
                      spacing: 12.0,
                      runSpacing: 12.0,
                      children: List.generate(widget.personas.length, (index) {
                        final category = widget.personas[index];
                        final isSelected = _selectedCategoryIndex == index;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategoryIndex = index),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? category.activeColor : Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: isSelected ? null : Border.all(color: Colors.grey.shade400),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(category.emoji, style: GoogleFonts.inter(fontSize: 14)),
                                const SizedBox(width: 6),
                                Text(category.label, style: GoogleFonts.inter(color: const Color(0xFF2D2D2D), fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600, fontSize: 14)),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 40),
                    GestureDetector(
                      onTap: () {
                        TaskItem updatedTask = TaskItem(
                          title: _titleController.text.trim().isEmpty ? 'Untitled Task' : _titleController.text.trim(),
                          description: _descController.text.trim(),
                          deadline: _deadlineController.text.trim().isEmpty ? 'No Date' : _deadlineController.text.trim(),
                          persona: widget.personas[_selectedCategoryIndex],
                        );
                        Navigator.pop(context, updatedTask); 
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(2), 
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18), 
                          gradient: const LinearGradient(colors: [Color(0xFFFF78AB), Color(0xFF5191FF)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(colors: [Color(0xFFFFCBE1), Color(0xFFCDE8FC)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                          ),
                          child: Center(
                            child: Text(
                              widget.taskToEdit == null ? 'Save Task' : 'Update Task',
                              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF2D2D2D)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildCustomBottomNav(), 
    );
  }

  Widget _buildLabel(String text) => Padding(padding: const EdgeInsets.only(bottom: 8.0), child: Text(text, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF2D2D2D))));

  Widget _buildTextField({required String hintText, int maxLines = 1, TextEditingController? controller}) => TextField(
    controller: controller,
    maxLines: maxLines,
    style: GoogleFonts.inter(color: const Color(0xFF2D2D2D), fontSize: 15),
    decoration: InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 15),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade400)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFFCBE1), width: 2)),
    ),
  );

  Widget _buildCustomBottomNav() => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))]),
    child: SafeArea(child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildStaticNavItem(Icons.home_outlined, 'Home', true), _buildStaticNavItem(Icons.people_outline, 'Personas', false), _buildStaticNavItem(Icons.bar_chart_outlined, 'Stats', false), _buildStaticNavItem(Icons.person_outline, 'Profile', false)])),
  );

  Widget _buildStaticNavItem(IconData icon, String label, bool isSelected) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    decoration: BoxDecoration(color: isSelected ? const Color(0xFFFFCBE1) : Colors.transparent, borderRadius: BorderRadius.circular(20)),
    child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: isSelected ? const Color(0xFF2D2D2D) : Colors.grey.shade500, size: 26), const SizedBox(height: 4), Text(label, style: GoogleFonts.inter(color: isSelected ? const Color(0xFF2D2D2D) : Colors.grey.shade500, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600, fontSize: 12))]),
  );
}