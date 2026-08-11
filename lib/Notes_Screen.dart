import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:study_flowproject/Detail_Screen.dart';
import 'LectureDetailed_Screen.dart';
import 'quiz_screen.dart';
import 'playback_screen.dart';
import 'Lecture_Model.dart' hide LectureDetailedScreen;
import 'l10n/app_localizations.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String selectedCategory = "All";
  String searchText = "";
  bool isAsc = true;

  StreamSubscription? _lecturesSub;
  StreamSubscription? _snapsSub;

  List<Map<String, dynamic>> _firebaseLectures = [];
  List<Map<String, dynamic>> _firebaseSnaps = [];

  // Complete list of academic subjects
  final List<String> _categories = [
    "All",
    "Computer Science",
    "Mathematics",
    "Physics",
    "Chemistry",
    "Biology",
    "Economics",
    "History",
    "Literature"
  ];

  @override
  void initState() {
    super.initState();
    _setupFirestoreStreams();
  }

  @override
  void dispose() {
    _lecturesSub?.cancel();
    _snapsSub?.cancel();
    super.dispose();
  }

  void _setupFirestoreStreams() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _lecturesSub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('lectures')
        .snapshots()
        .listen((snapshot) {
      final list = snapshot.docs.map((doc) {
        final data = doc.data();
        final timestamp = data['createdAt'] as Timestamp?;
        final dateStr = timestamp != null
            ? DateFormat('MMM dd, yyyy').format(timestamp.toDate())
            : 'Today';
        return {
          "id": doc.id,
          "type": "lecture",
          "title": data['title'] ?? 'Lecture',
          "subject": data['subject'] ?? 'General',
          "tags": List<String>.from(data['keywords'] ?? []),
          "date": dateStr,
          "explanation": data['transcript'] ?? '',
          "notes": List<String>.from(data['notes'] ?? []),
          "keywords": List<String>.from(data['keywords'] ?? []),
        };
      }).toList();

      setState(() {
        _firebaseLectures = list;
        _updateNotesData();
      });
    });

    _snapsSub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('snaps')
        .snapshots()
        .listen((snapshot) {
      final list = snapshot.docs.map((doc) {
        final data = doc.data();
        final timestamp = data['createdAt'] as Timestamp?;
        final dateStr = timestamp != null
            ? DateFormat('MMM dd, yyyy').format(timestamp.toDate())
            : 'Today';
        return {
          "id": doc.id,
          "type": "snap",
          "title": data['title'] ?? 'Calculus Concepts',
          "subject": data['subject'] ?? 'Mathematics',
          "tags": List<String>.from(data['keywords'] ?? []),
          "date": dateStr,
          "explanation": data['explanation'] ?? '',
          "notes": List<String>.from(data['notes'] ?? []),
          "keywords": List<String>.from(data['keywords'] ?? []),
        };
      }).toList();

      setState(() {
        _firebaseSnaps = list;
        _updateNotesData();
      });
    });
  }

  void _updateNotesData() {
    final combined = [..._firebaseLectures, ..._firebaseSnaps];
    if (combined.isNotEmpty) {
      notesData = combined;
    }
  }

  // Expanded fallback initial lectures dataset
  List<Map<String, dynamic>> notesData = [
    {
      "title": "Calculus III: Multivariable Functions",
      "subject": "Mathematics",
      "tags": ["Calculus", "Derivatives", "Maths"],
      "date": "Jul 20, 2026"
    },
    {
      "title": "Introduction to Neural Networks",
      "subject": "Computer Science",
      "tags": ["AI", "Deep Learning"],
      "date": "Jul 18, 2026"
    },
    {
      "title": "Linear Algebra: Vector Spaces & Matrices",
      "subject": "Mathematics",
      "tags": ["Matrices", "Vectors", "Maths"],
      "date": "Jul 15, 2026"
    },
    {
      "title": "Quantum Mechanics & Wave Functions",
      "subject": "Physics",
      "tags": ["Quantum", "Physics"],
      "date": "Jul 12, 2026"
    },
    {
      "title": "Differential Equations & Applications",
      "subject": "Mathematics",
      "tags": ["ODE", "Integrals", "Maths"],
      "date": "Jul 10, 2026"
    },
    {
      "title": "Data Structures & Algorithms in Dart",
      "subject": "Computer Science",
      "tags": ["DSA", "Coding"],
      "date": "Jul 05, 2026"
    },
    {
      "title": "Organic Chemistry: Reaction Mechanisms",
      "subject": "Chemistry",
      "tags": ["Reactions", "Molecules"],
      "date": "Jun 28, 2026"
    },
    {
      "title": "Microeconomics: Supply and Demand Models",
      "subject": "Economics",
      "tags": ["Market", "Finance"],
      "date": "Jun 22, 2026"
    },
    {
      "title": "Cellular Biology & Genetics",
      "subject": "Biology",
      "tags": ["DNA", "Genetics"],
      "date": "Jun 15, 2026"
    },
  ];

  // FILTER + SEARCH + SORT
  List<Map<String, dynamic>> get filteredNotes {
    List<Map<String, dynamic>> list = notesData.where((note) {
      final matchCategory =
      selectedCategory == "All" ? true : note['subject'] == selectedCategory;

      final matchSearch = note['title']
          .toString()
          .toLowerCase()
          .contains(searchText.toLowerCase());

      return matchCategory && matchSearch;
    }).toList();

    list.sort((a, b) =>
    isAsc ? a['title'].compareTo(b['title']) : b['title'].compareTo(a['title']));

    return list;
  }

  // Safe category localization helper
  String _getLocalizedCategory(String rawCategory, AppLocalizations loc) {
    switch (rawCategory) {
      case "All":
        return "All";
      case "Computer Science":
        return "Computer Science";
      case "Mathematics":
        return "Mathematics";
      case "Physics":
        return "Physics";
      case "Chemistry":
        return "Chemistry";
      case "Biology":
        return "Biology";
      case "Economics":
        return "Economics";
      case "History":
        return "History";
      case "Literature":
        return "Literature";
      default:
        return rawCategory;
    }
  }

  // NAVIGATION
  void _openNotes(Map<String, dynamic> note) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LectureDetailScreen(
          lecture: LectureModel(
            title: note['title'] ?? '',
            subject: note['subject'] ?? '',
            explanation: note['explanation'] ?? '',
            formula: 'N/A',
            notes: List<String>.from(note['notes'] ?? []),
            keywords: List<String>.from(note['keywords'] ?? []),
            image: '',
          ),

        ),
      ),
    );
  }

  void _openQuiz(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => QuizArenaApp(title: title)),
    );
  }

  void _playLecture(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PlaybackScreen(title: title)),
    );
  }

  // DELETE POPUP
  void _confirmDelete(Map<String, dynamic> note, AppLocalizations loc, ThemeData theme) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          "Delete Lecture?",
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
        content: Text(
          "Are you sure you want to delete this lecture?",
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              "Cancel",
              style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (note.containsKey('id')) {
                final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';
                final collection = note['type'] == 'lecture' ? 'lectures' : 'snaps';
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection(collection)
                    .doc(note['id'])
                    .delete();
              } else {
                setState(() => notesData.remove(note));
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  // UI BUILD
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "All Lectures",
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isAsc ? Icons.arrow_upward : Icons.arrow_downward,
              color: primaryColor,
            ),
            onPressed: () => setState(() => isAsc = !isAsc),
          )
        ],
      ),
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
              ),
              child: TextField(
                onChanged: (val) => setState(() => searchText = val),
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: primaryColor),
                  hintText: "Search lectures...",
                  hintStyle: TextStyle(
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),

          // HORIZONTAL FILTER CHIPS
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final localizedName = _getLocalizedCategory(category, loc);
                return _chip(category, localizedName, theme, primaryColor);
              },
            ),
          ),

          const SizedBox(height: 10),

          // LECTURES LIST
          Expanded(
            child: filteredNotes.isEmpty
                ? Center(
              child: Text(
                "No lectures found for '${_getLocalizedCategory(selectedCategory, loc)}'",
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.4),
                ),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredNotes.length,
              itemBuilder: (context, index) {
                return _card(filteredNotes[index], loc, theme, primaryColor);
              },
            ),
          ),
        ],
      ),
    );
  }

  // CHIP WIDGET
  Widget _chip(
      String rawValue, String displayLabel, ThemeData theme, Color primaryColor) {
    bool selected = selectedCategory == rawValue;

    return GestureDetector(
      onTap: () => setState(() => selectedCategory = rawValue),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? primaryColor : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? primaryColor
                : theme.dividerColor.withOpacity(0.12),
          ),
        ),
        child: Text(
          displayLabel,
          style: TextStyle(
            color: selected
                ? Colors.white
                : theme.colorScheme.onSurface.withOpacity(0.7),
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // CARD WIDGET
  Widget _card(Map<String, dynamic> note, AppLocalizations loc,
      ThemeData theme, Color primaryColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE + DATE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  note['title'],
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                note['date'],
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.4),
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // SUBJECT NAME
          Text(
            _getLocalizedCategory(note['subject'], loc),
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          // ACTION BUTTONS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _btn(Icons.article, "Notes", Colors.blue, theme,
                      () => _openNotes(note)),
              _btn(Icons.quiz, loc.takeQuiz, Colors.purple, theme,
                      () => _openQuiz(note['title'])),
              _btn(Icons.play_arrow, loc.listen, Colors.green, theme,
                      () => _playLecture(note['title'])),
              IconButton(
                onPressed: () => _confirmDelete(note, loc, theme),
                icon: const Icon(Icons.delete, color: Colors.redAccent),
              )
            ],
          )
        ],
      ),
    );
  }

  // ACTION BUTTON DESIGN
  Widget _btn(IconData icon, String text, Color color, ThemeData theme,
      VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      onTapUp: (_) {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.6), width: 1.3),
          borderRadius: BorderRadius.circular(10),
          color: color.withOpacity(0.08),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}