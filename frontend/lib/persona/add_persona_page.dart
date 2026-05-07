import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend/home/persona_item.dart';

class AddPersonaPage extends StatefulWidget {
  final PersonaItem? personaToEdit;

  const AddPersonaPage({Key? key, this.personaToEdit}) : super(key: key);

  @override
  State<AddPersonaPage> createState() => _AddPersonaPageState();
}

class _AddPersonaPageState extends State<AddPersonaPage> {
  late TextEditingController _nameController;
  late TextEditingController _emojiController;
  late Color _selectedColor;

  final List<Color> _colorOptions = [
    const Color(0xFFFFCBE1),
    const Color(0xFFCDE8FC),
    const Color(0xFFFFF4B3),
    const Color(0xFFD4F0D4),
    const Color(0xFFE2D1F9),
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.personaToEdit?.label ?? '');
    _emojiController = TextEditingController(text: widget.personaToEdit?.emoji ?? '');
    _selectedColor = widget.personaToEdit?.activeColor ?? const Color(0xFFFFCBE1);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emojiController.dispose();
    super.dispose();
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
              const SizedBox(height: 10),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 28, color: Color(0xFF2D2D2D)),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    widget.personaToEdit == null ? 'Add Persona' : 'Edit Persona',
                    style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: const Color(0xFF2D2D2D)),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              _buildLabel('Persona Name *'),
              _buildTextField(hintText: 'e.g. Work Mode', controller: _nameController),
              const SizedBox(height: 20),
              _buildLabel('Emoji *'),
              _buildTextField(hintText: 'Pick an emoji', controller: _emojiController),
              const SizedBox(height: 20),
              _buildLabel('Theme Color'),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _colorOptions.map((color) {
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedColor == color ? const Color(0xFF2D2D2D) : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),
              GestureDetector(
                onTap: () {
                  if (_nameController.text.isNotEmpty && _emojiController.text.isNotEmpty) {
                    Navigator.pop(
                      context,
                      PersonaItem(
                        label: _nameController.text,
                        emoji: _emojiController.text,
                        activeColor: _selectedColor,
                      ),
                    );
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF78AB), Color(0xFF5191FF)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFCBE1), Color(0xFFCDE8FC)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        widget.personaToEdit == null ? 'Save Persona' : 'Update Persona',
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF2D2D2D)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Text(text, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF2D2D2D))),
      );

  Widget _buildTextField({required String hintText, TextEditingController? controller}) => TextField(
        controller: controller,
        style: GoogleFonts.inter(color: const Color(0xFF2D2D2D), fontSize: 15),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 15),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.grey)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFFCBE1), width: 2)),
        ),
      );
}