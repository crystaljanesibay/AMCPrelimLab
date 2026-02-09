import 'package:flutter/material.dart';
import '../widgets/persona_card.dart';
import '../services/gemini_service.dart';
import 'chat_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const DashboardScreen({super.key, required this.onToggleTheme});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

///
class _DashboardScreenState extends State<DashboardScreen> {
  final List<Map<String, dynamic>> personas = [
    {
      'name': 'Lawyer',
      'icon': Icons.gavel,
      'color': const Color(0xFF90A4AE), // darker pastel blue-grey
    },
    {
      'name': 'Artist',
      'icon': Icons.brush,
      'color': const Color(0xFFC5A3FF), // darker pastel lavender
    },
    {
      'name': 'Web Expert',
      'icon': Icons.web,
      'color': const Color(0xFF81D4FA), // darker pastel blue
    },
    {
      'name': 'Web3 Specialist',
      'icon': Icons.currency_bitcoin,
      'color': const Color(0xFFFFCC80), // darker pastel orange
    },
    {
      'name': 'Veterinarian',
      'icon': Icons.pets,
      'color': const Color(0xFFA5D6A7), // darker pastel green
    },
  ];
  ///

  // ✅ ADDED: language selector state
  String selectedLanguage = 'English';

  void _createPersona() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Create Persona'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Persona name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;

              setState(() {
                personas.add({
                  'name': controller.text.trim(),
                  'icon': Icons.person,
                  'color': Colors.teal,
                  'isCreated': true, ///
                });
              });

              Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  ///
  void _deleteCreatedPersona(Map<String, dynamic> persona) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Persona'),
        content: Text('Delete "${persona['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                personas.remove(persona);
              });
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  ///

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.7), //
        elevation: 0,

        title: Text( ///
          'Choose a Persona',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),

        actions: [
          // ✅ ADDED: language dropdown
          DropdownButton<String>(
            value: selectedLanguage,
            dropdownColor: Colors.black,
            underline: const SizedBox(),
            items: GeminiService.languages.keys.map((lang) {
              return DropdownMenuItem(
                value: lang,
                child: Text(
                  lang,
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedLanguage = value!;
              });
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.brightness_6,
              color: Colors.white,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/brain_bg.png'),
            repeat: ImageRepeat.repeat,
            opacity: 0.06,
          ),
        ),
        child: SafeArea(

          child: ListView.separated(  ///

            padding: const EdgeInsets.all(16),
            itemCount: personas.length + 1,

            separatorBuilder: (_, __) => const SizedBox(height: 16),  ///

            itemBuilder: (_, i) {
              if (i == personas.length) {
                return GestureDetector(
                  onTap: _createPersona,
                  child: Card(
                    color: Colors.black.withOpacity(0.7), //
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, color: Colors.white),
                          SizedBox(width: 8),

                          Text(
                            'Create Persona',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final p = personas[i];
              return PersonaCard(
                title: p['name'] as String,
                icon: p['icon'] as IconData,
                color: p['color'] as Color,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        persona: p['name'] as String,
                        language: selectedLanguage, // ✅ PASS LANGUAGE
                      ),
                    ),
                  );
                },
                ///
                onDelete: p['isCreated'] == true
                    ? () => _deleteCreatedPersona(p)
                    : null,
                ///
              );
            },
          ),
        ),
      ),
    );
  }
}
