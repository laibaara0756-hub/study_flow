import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// Make sure to import your actual AIService file here:
// import 'package:your_app/services/ai_service.dart';

/// FirestoreBackendListener simulates the Cloud Functions / Firestore-triggered backend.
/// It listens to collections and processes uploads asynchronously, updating step progress
/// in Firestore so that the UI can update in real-time.
class FirestoreBackendListener {
  static StreamSubscription? _lecturesSubscription;
  static StreamSubscription? _snapsSubscription;
  static String? _activeUid;

  /// Initializes listeners for the logged-in user.
  static void listenToUserTasks(String uid) {
    if (_activeUid == uid) return;
    cancel();

    _activeUid = uid;

    // 1. Audio lecture listener
    _lecturesSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('lectures')
        .where('status', isEqualTo: 'uploaded')
        .snapshots()
        .listen(
          (snapshot) {
        for (var change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final docId = change.doc.id;
            final data = change.doc.data();
            if (data != null) {
              _processAudioDoc(uid, docId, data);
            }
          }
        }
      },
      onError: (error) {
        debugPrint("Error in lectures subscription: $error");
      },
    );

    // 2. Camera snap OCR listener
    _snapsSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('snaps')
        .where('status', isEqualTo: 'detecting')
        .snapshots()
        .listen(
          (snapshot) {
        for (var change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final docId = change.doc.id;
            final data = change.doc.data();
            if (data != null) {
              _processSnapDoc(uid, docId, data);
            }
          }
        }
      },
      onError: (error) {
        debugPrint("Error in snaps subscription: $error");
      },
    );
  }

  /// Cancels all subscriptions when logging out or changing users.
  static void cancel() {
    _lecturesSubscription?.cancel();
    _lecturesSubscription = null;
    _snapsSubscription?.cancel();
    _snapsSubscription = null;
    _activeUid = null;
  }

  static Future<void> _processAudioDoc(
      String uid, String docId, Map<String, dynamic> data) async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('lectures')
        .doc(docId);

    try {
      // Step 1: Transcribing
      await docRef.update({'status': 'transcribing'});
      await Future.delayed(const Duration(milliseconds: 1500));

      // Replace AIService call with your actual AIService implementation or model class call
      final Map<String, dynamic> results = await AIService.transcribeAndSummarizeAudio(
        data['audioUrl'] ?? '',
        data['title'] ?? 'New Lecture',
        data['subject'] ?? 'General',
      );

      // Step 2: Extracting Concepts
      await docRef.update({
        'status': 'extracting_concepts',
        'transcript': results['explanation'] ?? '',
      });
      await Future.delayed(const Duration(milliseconds: 1500));

      // Step 3: Generating Notes
      await docRef.update({
        'status': 'generating_notes',
        'keywords': List<String>.from(results['keywords'] ?? []),
      });
      await Future.delayed(const Duration(milliseconds: 1500));

      // Step 4: Completed
      await docRef.update({
        'status': 'completed',
        'notes': List<String>.from(results['notes'] ?? []),
      });
    } catch (e) {
      debugPrint("Error in background audio processor: $e");
      await docRef.update({'status': 'error', 'errorMessage': e.toString()});
    }
  }

  static Future<void> _processSnapDoc(
      String uid, String docId, Map<String, dynamic> data) async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('snaps')
        .doc(docId);

    try {
      // Step 1: Recognizing
      await docRef.update({'status': 'recognizing'});
      await Future.delayed(const Duration(milliseconds: 1500));

      final imageUrl = data['imageUrl'] ?? '';
      if (imageUrl.isEmpty) {
        throw Exception("ImageUrl is empty");
      }

      // Download image bytes
      final response = await http
          .get(Uri.parse(imageUrl))
          .timeout(const Duration(seconds: 15));
      final bytes = response.bodyBytes;

      // Replace AIService call with your actual AIService implementation or model class call
      final Map<String, dynamic> results = await AIService.extractTextFromImage(bytes);

      // Step 2: Structuring
      await docRef.update({
        'status': 'structuring',
        'title': results['title'] ?? 'Calculus Concepts',
        'subject': results['subject'] ?? 'Mathematics',
        'explanation': results['explanation'] ?? '',
      });
      await Future.delayed(const Duration(milliseconds: 1500));

      // Step 3: Generating
      await docRef.update({
        'status': 'generating',
        'keywords': List<String>.from(results['keywords'] ?? []),
      });
      await Future.delayed(const Duration(milliseconds: 1500));

      // Step 4: Completed
      await docRef.update({
        'status': 'completed',
        'notes': List<String>.from(results['notes'] ?? []),
      });
    } catch (e) {
      debugPrint("Error in background OCR processor: $e");
      await docRef.update({'status': 'error', 'errorMessage': e.toString()});
    }
  }
}

/// Fallback / Placeholder class for AIService if not yet imported.
/// Replace this with your actual AIService class import in production.
class AIService {
  static Future<Map<String, dynamic>> transcribeAndSummarizeAudio(
      String audioUrl, String title, String subject) async {
    // Placeholder return structure
    return {
      'explanation': 'Audio content successfully processed and transcribed.',
      'keywords': ['Audio', 'Lecture', 'Summary'],
      'notes': ['Key point 1', 'Key point 2'],
    };
  }

  static Future<Map<String, dynamic>> extractTextFromImage(Uint8List bytes) async {
    // Placeholder return structure
    return {
      'title': 'Extracted Image Document',
      'subject': 'General',
      'explanation': 'OCR processed image content successfully.',
      'keywords': ['OCR', 'Image', 'Extracted'],
      'notes': ['Note 1 from image', 'Note 2 from image'],
    };
  }
}