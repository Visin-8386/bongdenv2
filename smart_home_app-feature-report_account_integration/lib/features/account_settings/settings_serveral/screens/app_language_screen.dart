import 'package:flutter/material.dart';

class AppLanguageScreen extends StatefulWidget {
  final String initialLanguage;

  const AppLanguageScreen({super.key, required this.initialLanguage});

  @override
  State<AppLanguageScreen> createState() => _AppLanguageScreenState();
}

class _AppLanguageScreenState extends State<AppLanguageScreen> {
  late String _selectedLanguage;

  final List<Map<String, String>> _languages = [
    {'name': 'English (US)', 'flag': '🇺🇸'},
    {'name': 'English (UK)', 'flag': '🇬🇧'},
    {'name': 'Mandarin', 'flag': '🇨🇳'},
    {'name': 'Spanish', 'flag': '🇪🇸'},
    {'name': 'Hindi', 'flag': '🇮🇳'},
    {'name': 'French', 'flag': '🇫🇷'},
    {'name': 'Arabic', 'flag': '🇦🇪'}, // Using UAE flag as placeholder
    {'name': 'Russian', 'flag': '🇷🇺'},
    {'name': 'Japanese', 'flag': '🇯🇵'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.initialLanguage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () {
            // Return selected language when going back
            Navigator.pop(context, _selectedLanguage);
          },
        ),
        title: const Text(
          'App Language',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191919),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          itemCount: _languages.length,
          itemBuilder: (context, index) {
            final lang = _languages[index];
            final name = lang['name']!;
            final flag = lang['flag']!;
            final isSelected = _selectedLanguage == name;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedLanguage = name;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected
                        ? Border.all(color: const Color(0xFF4159E6), width: 1.5)
                        : Border.all(color: Colors.transparent, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        flag,
                        style: const TextStyle(fontSize: 32), // Flag roughly
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF191919),
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check,
                          color: Color(0xFF4159E6),
                          size: 24,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
