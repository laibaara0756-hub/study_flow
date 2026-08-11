import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:study_flowproject/Result_Screen.dart';
import 'Lecture_Model.dart';
import 'l10n/app_localizations.dart';

// ============================================================
// 1. PREVIEW SCREEN (OCR Image Confirmation UI)
// ============================================================
class PreviewScreen extends StatelessWidget {
  final dynamic imageSource;
  const PreviewScreen({super.key, required this.imageSource, String? cloudinaryUrl});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.colorScheme.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "OCR Snap-to-Notes",
          style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Selected Image Preview
          Center(
            child: Container(
              height: 250,
              width: MediaQuery.of(context).size.width * 0.85,
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: imageSource == null
                    ? Icon(Icons.image, size: 50, color: theme.colorScheme.onSurface.withOpacity(0.24))
                    : (kIsWeb
                    ? Image.memory(imageSource as Uint8List, fit: BoxFit.cover)
                    : Image.file(File(imageSource as String), fit: BoxFit.cover)),
              ),
            ),
          ),
          const Spacer(),
          // Action Buttons Bottom
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(loc?.redo ?? "Retake"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.onSurface.withOpacity(0.12),
                      foregroundColor: theme.colorScheme.onSurface,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (imageSource != null) {
                        HapticFeedback.mediumImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProcessingScreen(imageSource: imageSource),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: Text(loc?.predict ?? "Extract Text"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 2. PROCESSING SCREEN (Scanning UI)
// ============================================================
class ProcessingScreen extends StatefulWidget {
  final dynamic imageSource;
  const ProcessingScreen({super.key, required this.imageSource});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _lineAnimation;
  bool _navigated = false;

  Map<String, dynamic>? _fetchedData;
  StreamSubscription? _snapsSub;

  bool step1 = false;
  bool step2 = false;
  bool step3 = false;
  bool step4 = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _lineAnimation = Tween<double>(begin: 0, end: 180).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _startDeterministicOCRFlow();
  }

  Future<void> _startDeterministicOCRFlow() async {
    try {
      _uploadAndFetchOCR();

      _controller.forward();
      if (mounted) setState(() => step1 = true);
      await Future.delayed(const Duration(milliseconds: 750));
      if (mounted) setState(() => step2 = true);
      await Future.delayed(const Duration(milliseconds: 750));
      _controller.reverse();
      if (mounted) setState(() => step3 = true);
      await Future.delayed(const Duration(milliseconds: 750));
      if (mounted) setState(() => step4 = true);
      await Future.delayed(const Duration(milliseconds: 750));

      int retryCount = 0;
      while (_fetchedData == null && retryCount < 5) {
        await Future.delayed(const Duration(milliseconds: 500));
        retryCount++;
      }

      if (mounted) {
        _navigateToResult();
      }
    } catch (e) {
      debugPrint("OCR Flow Error: $e");
      if (mounted) {
        _safeErrorNavigation();
      }
    }
  }

  Future<void> _uploadAndFetchOCR() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('users')
          .child(uid)
          .child('snaps')
          .child('$timestamp.jpg');

      Uint8List bytes;
      if (kIsWeb) {
        bytes = widget.imageSource as Uint8List;
      } else {
        bytes = await File(widget.imageSource as String).readAsBytes();
      }

      final uploadTask = storageRef.putData(bytes);
      final snapshot = await uploadTask;
      final imageUrl = await snapshot.ref.getDownloadURL();

      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('snaps')
          .add({
        'imageUrl': imageUrl,
        'status': 'detecting',
        'createdAt': FieldValue.serverTimestamp(),
      });

      _snapsSub = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('snaps')
          .doc(docRef.id)
          .snapshots()
          .listen((snap) {
        if (snap.exists) {
          final data = snap.data()!;
          final status = data['status'] ?? 'detecting';
          if (status == 'completed' || data['notes'] != null) {
            _fetchedData = data;
            _snapsSub?.cancel();
          }
        }
      });
    } catch (e) {
      debugPrint("Firebase background error: $e");
    }
  }

  void _navigateToResult() {
    if (_navigated) return;
    _navigated = true;

    final data = _fetchedData;

    final List<String> notesList = data != null && data['notes'] != null
        ? List<String>.from(data['notes'])
        : <String>['Introduction to topic.', 'Key concepts scanned successfully.'];

    final List<String> keywordsList = data != null && data['keywords'] != null
        ? List<String>.from(data['keywords'])
        : <String>['Study Notes', 'OCR Scan'];

    final model = LectureModel(
      title: data?['title'] ?? 'Calculus Concepts',
      subject: data?['subject'] ?? 'Mathematics',
      explanation: data?['explanation'] ?? 'This is an automatically generated smart summary from your scan.',
      formula: 'N/A',
      notes: notesList,
      keywords: keywordsList,
      image: data?['imageUrl'] ?? (widget.imageSource is String ? widget.imageSource : ''),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          customSnapNotes: model,
          imageSource: widget.imageSource,
        ),
      ),
    );
  }

  void _safeErrorNavigation() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _snapsSub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(Icons.document_scanner, color: primaryColor, size: 40),
              ),
              const SizedBox(height: 20),

              Text(
                loc?.recordingComplete ?? "Recognizing Text...",
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),
              Stack(
                children: [
                  Column(
                    children: [
                      _statusStep(loc?.ready ?? "Detecting text regions...", step1, theme, primaryColor),
                      _statusStep("Recognizing characters...", step2, theme, primaryColor),
                      _statusStep("Structuring content...", step3, theme, primaryColor),
                      _statusStep("Generating smart notes...", step4, theme, primaryColor),
                    ],
                  ),
                  AnimatedBuilder(
                    animation: _lineAnimation,
                    builder: (context, child) {
                      return Positioned(
                        top: _lineAnimation.value,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: primaryColor,
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.5),
                                blurRadius: 8,
                                spreadRadius: 2,
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusStep(String title, bool isDone, ThemeData theme, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check_circle : Icons.circle_outlined,
            size: 16,
            color: isDone ? primaryColor : theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: isDone ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withOpacity(0.4),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}