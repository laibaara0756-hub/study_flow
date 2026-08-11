import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:study_flowproject/LectureDetailed_Screen.dart' hide RecordScreen;
import 'package:study_flowproject/playback_screen.dart';
import 'Detail_Screen.dart';
import 'Lecture_Model.dart';
import 'Profile_Screen.dart'; // ProfileScreen dynamic parameters ko target karta hai
import 'Quiz_Screen.dart';
import 'Record_Screen.dart' hide CameraScreen, LectureModel;
import 'Camera_Screen.dart';
import 'Notes_Screen.dart';
import 'ChatBot_Screen.dart';
import 'Relaxation_Screen.dart';
import 'Translators_Screen.dart';
 // Apni file ka sahi path yahan likeliness

import 'l10n/app_localizations.dart';

class StudyApp extends StatefulWidget {
  final Function(Locale) onLocaleChange;

  const StudyApp({
    super.key,
    required this.onLocaleChange,
  });

  @override
  State<StudyApp> createState() => _StudyAppState();
}

class _StudyAppState extends State<StudyApp> {
  bool isDarkMode = true;

  // Dynamic State Variables
  String _studentName = "";
  int _averageScore = 87;

  StreamSubscription<User?>? _authSub;

  @override
  void initState() {
    super.initState();

    // Turant current user check karo (agar already logged in hai to)
    _applyUserName(FirebaseAuth.instance.currentUser);

    // Har login/logout/switch pe automatically listen karo
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      _applyUserName(user);
    });
  }

  void _applyUserName(User? user) {
    setState(() {
      if (user != null) {
        final displayName = user.displayName?.trim();
        _studentName = (displayName != null && displayName.isNotEmpty)
            ? displayName
            : (user.email?.split('@').first ?? "Student");
      } else {
        _studentName = "";
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void _changeLanguage(String languageCode) {
    widget.onLocaleChange(Locale(languageCode));
  }

  // Live updates functions
  void _updateStudentName(String newName) {
    setState(() {
      _studentName = newName;
    });
  }

  void _updateScore(int newScore) {
    setState(() {
      _averageScore = newScore;
    });
  }

  @override
  Widget build(BuildContext context) {
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F111A),
      cardColor: const Color(0xFF1A1F2E),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF6C63FF),
        surface: Color(0xFF1A1F2E),
        onSurface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1A1F2E),
        selectedItemColor: Color(0xFF6C63FF),
        unselectedItemColor: Colors.grey,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
    );

    final lightTheme = ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      cardColor: Colors.grey.shade100,
      colorScheme: ColorScheme.light(
        primary: const Color(0xFF6C63FF),
        surface: Colors.white,
        onSurface: Colors.black87,
        outlineVariant: Colors.grey.shade300,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: Color(0xFF6C63FF),
        unselectedItemColor: Colors.grey,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.black87),
        bodyMedium: TextStyle(color: Colors.black54),
      ),
    );

    return Theme(
      data: isDarkMode ? darkTheme : lightTheme,
      child: MainNavigation(
        isDarkMode: isDarkMode,
        studentName: _studentName,
        averageScore: _averageScore,
        onThemeChanged: () {
          setState(() {
            isDarkMode = !isDarkMode;
          });
        },
        onLanguageChanged: _changeLanguage,
        onNameChanged: _updateStudentName,
        onScoreChanged: _updateScore,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MAIN NAVIGATION
// ─────────────────────────────────────────────

class MainNavigation extends StatefulWidget {
  final bool isDarkMode;
  final String studentName;
  final int averageScore;
  final VoidCallback onThemeChanged;
  final Function(String) onLanguageChanged;
  final Function(String) onNameChanged;
  final Function(int) onScoreChanged;

  const MainNavigation({
    super.key,
    required this.isDarkMode,
    required this.studentName,
    required this.averageScore,
    required this.onThemeChanged,
    required this.onLanguageChanged,
    required this.onNameChanged,
    required this.onScoreChanged,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // ProfileScreen ko dynamic fields aur functions ke sath inject kiya gaya hai
    final List<Widget> screens = [
      HomeScreen(
        onSeeAllPressed: () => setState(() => _selectedIndex = 1),
        onThemeToggle: widget.onThemeChanged,
        isDark: widget.isDarkMode,
        onLanguageSelect: widget.onLanguageChanged,
        studentName: widget.studentName,
        averageScore: widget.averageScore,
      ),
      LibraryScreen(isDark: widget.isDarkMode),
      ProfileScreen(
        isDark: widget.isDarkMode,
        studentName: widget.studentName,
        averageScore: widget.averageScore,
        onNameChanged: widget.onNameChanged,
        onScoreChanged: widget.onScoreChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: theme.bottomNavigationBarTheme.backgroundColor,
        selectedItemColor: theme.bottomNavigationBarTheme.selectedItemColor,
        unselectedItemColor: theme.bottomNavigationBarTheme.unselectedItemColor,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_filled), label: loc.home),
          BottomNavigationBarItem(
              icon: const Icon(Icons.library_books), label: loc.library),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person), label: loc.profile),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HOME SCREEN
// ─────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  final VoidCallback onSeeAllPressed;
  final VoidCallback onThemeToggle;
  final Function(String) onLanguageSelect;
  final bool isDark;
  final String studentName;
  final int averageScore;

  const HomeScreen({
    super.key,
    required this.onSeeAllPressed,
    required this.onThemeToggle,
    required this.onLanguageSelect,
    required this.isDark,
    required this.studentName,
    required this.averageScore,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _showLanguageDialog(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final languages = [
      {"name": "English", "code": "en", "flag": "🇬🇧"},
      {"name": "اردو", "code": "ur", "flag": "🇵🇰"},
      {"name": "Deutsch", "code": "de", "flag": "🇩🇪"},
      {"name": "Français", "code": "fr", "flag": "🇫🇷"},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.selectLanguage,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...languages.map(
                  (lang) => ListTile(
                leading: Text(lang['flag']!,
                    style: const TextStyle(fontSize: 24)),
                title: Text(
                  lang['name']!,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  widget.onLanguageSelect(lang['code']!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final Color txtColor = theme.colorScheme.onSurface;
    final Color cardColor = theme.cardColor;

    // Sahi Greeting Calculation Logic
    final int hour = DateTime.now().hour;
    final String greeting = hour < 12
        ? loc.goodMorning
        : hour < 17
        ? loc.goodAfternoon
        : loc.goodEvening;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: _buildHeader(txtColor, context, greeting, widget.studentName),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: _buildCircularGrowthCard(loc),
              ),
              const SizedBox(height: 25),
              _sectionTitle(loc.yourProgress, txtColor),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 15),
                child: _buildProgressRow(cardColor, txtColor, loc),
              ),
              const SizedBox(height: 10),
              _sectionTitle(loc.quickActions, txtColor),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 15),
                child: _buildQuickActionsGrid(context, cardColor, loc),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: _buildRecentLecturesHeader(txtColor, loc),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 15),
                child: _buildLectureList(cardColor, txtColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
      Color txtColor, BuildContext context, String greeting, String studentName) {
    final theme = Theme.of(context);
    // Dynamic Avatar Letter (First character of the student's name)
    final String initialLetter = studentName.isNotEmpty ? studentName[0].toUpperCase() : "S";

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(greeting, style: const TextStyle(color: Colors.grey)),
            Text(
              studentName,
              style: TextStyle(
                  color: txtColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(
                widget.isDark ? Icons.nightlight_round : Icons.wb_sunny,
                color: Colors.purpleAccent,
              ),
              onPressed: widget.onThemeToggle,
            ),
            IconButton(
              icon: Icon(Icons.language,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                  size: 26),
              onPressed: () => _showLanguageDialog(context),
            ),
            Icon(Icons.notifications_none,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                size: 28),
            const SizedBox(width: 10),
            CircleAvatar(
              backgroundColor: const Color(0xFF6C63FF),
              child: Text(
                initialLetter,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCircularGrowthCard(AppLocalizations loc) {
    // Dynamic percentage calculated based on dynamic score
    final double progressValue = widget.averageScore / 100.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF4B45AD)]),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF6C63FF).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8))
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 75,
                height: 75,
                child: CircularProgressIndicator(
                  value: progressValue,
                  strokeWidth: 8,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              Text(
                "${widget.averageScore}%",
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.greatProgress,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Text(
                  loc.nextTarget,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow(
      Color cardColor, Color txtColor, AppLocalizations loc) =>
      Row(children: [
        Expanded(
            child: _progressCard(Icons.timer, "12h", loc.hours,
                Colors.blueAccent, cardColor, txtColor)),
        const SizedBox(width: 12),
        Expanded(
            child: _progressCard(Icons.mic, "5", loc.lectures,
                Colors.purpleAccent, cardColor, txtColor)),
        const SizedBox(width: 12),
        Expanded(
          // Dynamic score output linked directly to widget state
            child: _progressCard(Icons.emoji_events, "${widget.averageScore}%", loc.score,
                Colors.orangeAccent, cardColor, txtColor)),
      ]);

  Widget _progressCard(
      IconData icon,
      String value,
      String label,
      Color color,
      Color cardColor,
      Color txtColor,
      ) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 5),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: txtColor,
                    fontSize: 16)),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      );

  Widget _buildQuickActionsGrid(
      BuildContext context, Color cardColor, AppLocalizations loc) {
    final List<Map<String, dynamic>> actions = [
      {
        "icon": Icons.mic,
        "label": loc.record,
        "color": Colors.purpleAccent,
        "target":  RecordScreen(),
      },
      {
        "icon": Icons.chat_bubble_outline,
        "label": loc.aiChat,
        "color": Colors.blueAccent,
        "target": ChatbotScreen(),
      },
      {
        "icon": Icons.translate,
        "label": loc.translate,
        "color": Colors.redAccent,
        "target": TranslatorScreen(),
      },
      {
        "icon": Icons.note_add_outlined,
        "label": loc.notes,
        "color": Colors.orangeAccent,
        "target": const NotesScreen(),
      },
      {
        "icon": Icons.document_scanner_outlined,
        "label": loc.scanner,
        "color": Colors.blueAccent,
        "target": const CameraScreen(),
      },
      {
        "icon": Icons.spa_outlined,
        "label": "Relax Mode",
        "color": Colors.greenAccent,
        "target": const RelaxationScreen(),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        final item = actions[index];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => item['target'] as Widget),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: (item['color'] as Color).withOpacity(0.15)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Icon(item['icon'] as IconData,
                    color: item['color'] as Color, size: 30),
              ),
              const SizedBox(height: 5),
              Text(
                item['label'] as String,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title, Color txtColor) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20.0),
    child: Text(
      title,
      style: TextStyle(
          color: txtColor, fontSize: 18, fontWeight: FontWeight.bold),
    ),
  );

  Widget _buildRecentLecturesHeader(Color txtColor, AppLocalizations loc) =>
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            loc.recentLectures,
            style: TextStyle(
                color: txtColor, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          TextButton(
            onPressed: widget.onSeeAllPressed,
            child: Text(
              loc.seeAll,
              style: const TextStyle(
                  color: Color(0xFF6C63FF), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      );

  Widget _buildLectureList(Color cardColor, Color txtColor) {
    final loc = AppLocalizations.of(context)!;
    return Column(
      children: [
        _lectureTile(
            loc.lectureTitle1, loc.lectureSubject1, cardColor, txtColor),
        _lectureTile(
            loc.lectureTitle2, loc.lectureSubject2, cardColor, txtColor),
      ],
    );
  }

  Widget _lectureTile(
      String title,
      String subject,
      Color cardColor,
      Color txtColor,
      ) =>
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: cardColor, borderRadius: BorderRadius.circular(15)),
        child: Row(
          children: [
            const Icon(Icons.description, color: Color(0xFF6C63FF)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: txtColor)),
                  Text(subject,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: 14, color: txtColor.withOpacity(0.3)),
          ],
        ),
      );
}

// ─────────────────────────────────────────────
// LIBRARY SCREEN
// ─────────────────────────────────────────────

class LibraryScreen extends StatefulWidget {
  final bool isDark;
  const LibraryScreen({super.key, required this.isDark});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<Map<String, dynamic>> notesData = [
    {
      "title": "Lecture 04/04/2026",
      "category": "General",
      "date": "Apr 4, 2026",
      "time": "1h 0m"
    },
    {
      "title": "Neural Networks",
      "category": "Computer Science",
      "date": "Apr 2, 2026",
      "time": "45m"
    },
    {
      "title": "Thermodynamics",
      "category": "Physics",
      "date": "Mar 30, 2026",
      "time": "55m"
    },
    {
      "title": "Digital Logic Design",
      "category": "CS",
      "date": "Mar 28, 2026",
      "time": "1h 15m"
    },
    {
      "title": "Linear Algebra",
      "category": "Maths",
      "date": "Mar 25, 2026",
      "time": "50m"
    },
  ];

  void _openNotes(String title, String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LectureDetailScreen(
          lecture: LectureModel(
            title: title,
            subject: category,
            explanation: 'Transcript for $title...',
            formula: '',
            notes: [],
            keywords: [],
            image: '',
          ),
        ),
      ),
    );
  }

  void _openQuiz(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizArenaApp(title: title),
      ),
    );
  }

  void _playLecture(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlaybackScreen(title: title),
      ),
    );
  }

  void _confirmDelete(int index) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: theme.cardColor,
        title: Text(loc.deleteNote,
            style: TextStyle(color: theme.colorScheme.onSurface)),
        content: Text(loc.areYouSure,
            style:
            TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () {
              setState(() => notesData.removeAt(index));
              Navigator.pop(context);
            },
            child:
            Text(loc.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final Color pageBg = theme.scaffoldBackgroundColor;
    final Color appbarTxtColor = theme.colorScheme.onSurface;
    final Color cardColor = theme.cardColor;
    final Color titleTxtColor = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          loc.library,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: appbarTxtColor,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: Color(0xFF6C63FF),
              size: 28,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const RecordScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notesData.length,
        itemBuilder: (context, index) {
          final item = notesData[index];
          return _buildCard(
            index,
            item['title'] as String,
            item['category'] as String,
            item['date'] as String,
            item['time'] as String,
            cardColor,
            titleTxtColor,
            loc,
          );
        },
      ),
    );
  }

  Widget _buildCard(
      int index,
      String title,
      String category,
      String date,
      String time,
      Color cardColor,
      Color titleTxtColor,
      AppLocalizations loc,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.mic, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: titleTxtColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            category.toUpperCase(),
            style: const TextStyle(color: Colors.blue, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Text(
            "$date • $time",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _actionBtn(Icons.description, loc.notesTab, Colors.blue,
                      () => _openNotes(title, category)),
              _actionBtn(Icons.quiz, loc.quiz, Colors.purple,
                      () => _openQuiz(title)),
              _actionBtn(Icons.play_arrow, loc.play, Colors.green,
                      () => _playLecture(title)),
              GestureDetector(
                onTap: () => _confirmDelete(index),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete,
                      color: Colors.red, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(
      IconData icon,
      String text,
      Color color,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}