import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 👈 Provider import kiya
import 'AppStateProvider.dart'; // 👈 AppStateProvider import kiya

String selectedLanguageCode = 'en';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  static const Color darkBg = Color(0xFF19191A);
  static const Color magentaGlow = Color(0xFFC714AD);
  static const Color deepPurpleGlow = Color(0xFF6B21FF);
  static const Color btnColor = Color(0xFF8B5CF6); // Purple color
  static const Color accentCyan = Color(0xFF33E1ED);

  final List<Map<String, dynamic>> _languages = [
    {
      "name": "Urdu",
      "desc": "Improve reading, writing & speaking",
      "flag": "🇵🇰",
      "code": "ur",
      "isSelected": false
    },
    {
      "name": "English",
      "desc": "Enhance communication skills",
      "flag": "🇬🇧",
      "code": "en",
      "isSelected": false
    },
    {
      "name": "German",
      "desc": "Boost career opportunities",
      "flag": "🇩🇪",
      "code": "de",
      "isSelected": false
    },
    {
      "name": "French",
      "desc": "Learn a new language",
      "flag": "🇫🇷",
      "code": "fr",
      "isSelected": false
    },
  ];

  int get _selectedCount =>
      _languages.where((lang) => lang['isSelected'] == true).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: Stack(
        children: [
          Positioned(top: -100, right: -100, child: _glow(magentaGlow)),
          Positioned(bottom: -100, left: -100, child: _glow(deepPurpleGlow)),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  const Text(
                    "Select Languages",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Choose languages you want to learn",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Expanded(
                    child: ListView.builder(
                      itemCount: _languages.length,
                      itemBuilder: (context, index) {
                        final lang = _languages[index];
                        final isSelected = lang['isSelected'] == true;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              for (var item in _languages) {
                                item['isSelected'] = false;
                              }
                              lang['isSelected'] = true;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF161923),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? accentCyan
                                    : Colors.white24,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(lang['flag'],
                                    style: const TextStyle(fontSize: 28)),
                                const SizedBox(width: 16),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang['name'],
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18),
                                      ),
                                      Text(
                                        lang['desc'],
                                        style: const TextStyle(
                                            color: Colors.white54),
                                      ),
                                    ],
                                  ),
                                ),

                                Icon(
                                  isSelected
                                      ? Icons.check
                                      : Icons.circle_outlined,
                                  color:
                                  isSelected ? accentCyan : Colors.white38,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  Text(
                    "SELECTED ($_selectedCount)",
                    style: const TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 20),

                  // Continue Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: btnColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        // ── AppStateProvider ko call karne ka sahi aur direct tareeqa ──
                        final appState = Provider.of<AppStateProvider>(context, listen: false);

                        if (_selectedCount > 0) {
                          final chosen = _languages.firstWhere((e) => e['isSelected'] == true);
                          final code = chosen['code'] as String;
                          selectedLanguageCode = code;

                          // Language update karein
                          appState.setLocale(Locale(code));
                        } else {
                          // Default language set karein
                          appState.setLocale(Locale(selectedLanguageCode));
                        }

                        // Next Screen par navigate karein aur back stack clear karein
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          'StudyApp',
                              (route) => false,
                        );
                      },
                      child: const Text(
                        "Continue",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(Color color) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 90,
            spreadRadius: 50,
          )
        ],
      ),
    );
  }
}