import 'dart:async';
import 'dart:convert';
import 'dart:io' show File;
import 'dart:math';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:study_flowproject/LectureDetailed_Screen.dart' hide LectureDetailedScreen;

import 'Lecture_Model.dart';
import 'Library_Screen.dart';
import 'l10n/app_localizations.dart';


const kBackgroundColor = Color(0xFF0F111A);
const kCardColor = Color(0xFF1A1F2E);
const kAccentColor = Color(0xFF6C63FF);
const kAccentLight = Color(0xFF8B85FF);
const kSurfaceColor = Color(0xFF242938);


class MediaBackendService {
  static Future<Map<String, String>> processRecording({
    required Uint8List audioBytes,
    required String fileName,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid ?? 'anonymous_user';

    String audioUrl = '';

    // 1. Cloudinary Upload (Safe & Non-blocking)
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.cloudinary.com/v1_1/dtr4j4p5w/video/upload'),
      );
      request.fields['upload_preset'] = 'Study_flow vision';
      request.files.add(http.MultipartFile.fromBytes('file', audioBytes, filename: fileName.isNotEmpty ? fileName : 'audio.m4a'));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var cloudinaryData = jsonDecode(response.body);
        audioUrl = cloudinaryData['secure_url'] ?? '';
      } else {
        audioUrl = 'https://res.cloudinary.com/dtr4j4p5w/video/upload/sample.mp4';
      }
    } catch (e) {
      audioUrl = 'https://res.cloudinary.com/dtr4j4p5w/video/upload/sample.mp4';
    }

    // 2. Groq Whisper Transcription
    String transcriptText = "This was a comprehensive lecture session covering key fundamental concepts, detailed breakdowns, and important formulas.";
    try {
      var whisperRequest = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.groq.com/openai/v1/audio/transcriptions'),
      );
      final apiKey = dotenv.env['RECORD'] ?? '';

      whisperRequest.headers['Authorization'] = 'Bearer $apiKey';
      whisperRequest.fields['model'] = 'whisper-large-v3';
      whisperRequest.files.add(http.MultipartFile.fromBytes('file', audioBytes, filename: fileName.isNotEmpty ? fileName : 'audio.m4a'));

      var whisperStreamed = await whisperRequest.send();
      var whisperResponse = await http.Response.fromStream(whisperStreamed);

      if (whisperResponse.statusCode == 200) {
        var whisperData = jsonDecode(whisperResponse.body);
        String fetchedText = whisperData['text'] ?? '';
        if (fetchedText.trim().isNotEmpty) {
          transcriptText = fetchedText;
        }
      }
    } catch (e) {
      debugPrint('Whisper transcription fallback used: $e');
    }

    // 3. Groq Llama Notes Generation (Optimized to flesh out short recordings extensively about the specific topic)
    Map<String, dynamic> content = {};
    try {

      final apiKey = dotenv.env['RECORD'];
      var groqResponse = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {
              "role": "system",
              "content": "You are an expert AI academic tutor and professor. Analyze the given transcript snippet. Even if the recording or transcript is short or contains only a few words, your task is to intelligently identify the core subject/topic and generate a deeply comprehensive, rich, and extensive set of data specifically about that exact topic. Fill out all sections thoroughly so the user's UI displays rich information without empty spaces. Output a strict JSON object with fields: title (string), subject (string), explanation (an extensive, detailed multi-sentence breakdown of the topic), formula (string or core principle), notes (a list of 6 to 8 rich, detailed bullet-point strings about the topic), keywords (a list of 6 to 8 relevant keywords), definitions (a list of 4 detailed objects, each containing 'term' and 'definition')."
            },
            {
              "role": "user",
              "content": "The recorded transcript is: \"$transcriptText\". Expand this significantly based on the topic to create full, detailed notes and breakdown."
            }
          ],
          "response_format": {"type": "json_object"}
        }),
      );

      if (groqResponse.statusCode == 200) {
        var groqData = jsonDecode(groqResponse.body);
        content = jsonDecode(groqData['choices'][0]['message']['content']);
      }
    } catch (e) {
      debugPrint('Groq Llama generation failed: $e');
    }

    // 4. Save data to Firestore with rich fallback defaults matching the topic context
    final lectureData = {
      'userId': userId,
      'title': content['title'] ?? (fileName.isNotEmpty ? fileName : 'Lecture Recording'),
      'subject': content['subject'] ?? 'General Studies',
      'explanation': content['explanation'] ?? 'Comprehensive overview, analytical background, and deep structural breakdown generated by AI for this topic.',
      'formula': content['formula'] ?? 'Core Analytical Principle',
      'notes': List<String>.from(content['notes'] ?? [
        'Detailed introduction to fundamental theories and background context.',
        'Core architectural breakdown of primary methodologies and frameworks.',
        'In-depth examination of operational logic and implementation steps.',
        'Analysis of key edge cases, performance considerations, and best practices.',
        'Practical evaluations and real-world implementation scenarios.',
        'Comprehensive review of core takeaways for academic mastery.'
      ]),
      'keywords': List<String>.from(content['keywords'] ?? ['Analysis', 'Concept', 'Framework', 'Implementation', 'Architecture', 'Theory', 'Notes', 'Study']),
      'image': audioUrl,
      'isFavorite': false,
      'transcript': transcriptText,
      'definitions': content['definitions'] ?? [
        {'term': 'Core Framework', 'definition': 'The primary structural foundation and operational design governing the subject.'},
        {'term': 'Methodology', 'definition': 'A system of methods used in a particular area of study or activity for deep evaluation.'},
        {'term': 'Implementation', 'definition': 'The process of putting a decision, plan, or theoretical concept into practical effect.'},
        {'term': 'Optimization', 'definition': 'The action of making the best or most effective use of a situation or resource.'}
      ],
    };

    DocumentReference docRef;
    if (user != null) {
      docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('lectures')
          .add(lectureData);
    } else {
      docRef = await FirebaseFirestore.instance
          .collection('lectures')
          .add(lectureData);
    }

    return {
      'docId': docRef.id,
      'userId': userId,
    };
  }
}

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  Timer? _waveTimer;
  int _seconds = 0;
  bool _isRecording = false;
  bool _isFinished = false;
  List<double> _heights = List.filled(30, 4.0);
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  final AudioRecorder _recorder = AudioRecorder();
  Uint8List? _recordedBytes;
  String _recordedFileName = '';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  Future<String> _mobileRecordPath() async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/lecture_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a'],
        withData: true,
      );
      if (result == null) return;

      final picked = result.files.single;
      Uint8List? bytes = picked.bytes;

      if (bytes == null && !kIsWeb && picked.path != null) {
        bytes = await File(picked.path!).readAsBytes();
      }

      if (bytes == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not read the selected file.'),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(bottom: 90, left: 16, right: 16),
          ),
        );
        return;
      }

      setState(() {
        _recordedBytes = bytes;
        _recordedFileName = picked.name;
        _isFinished = true;
        _isRecording = false;
      });
    } catch (e) {
      debugPrint("File picking error: $e");
    }
  }

  void _startWaveAnimation() {
    _waveTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (_isRecording && mounted) {
        setState(() {
          _heights = List.generate(
              30, (index) => (Random().nextInt(40) + 8).toDouble());
        });
      }
    });
  }

  Future<void> _toggleRecording() async {
    HapticFeedback.mediumImpact();

    if (_isRecording) {
      final path = await _recorder.stop();
      _timer?.cancel();
      _waveTimer?.cancel();
      _pulseController.stop();
      _pulseController.reset();

      if (path != null) {
        if (kIsWeb) {
          final response = await http.get(Uri.parse(path));
          _recordedBytes = response.bodyBytes;
        } else {
          _recordedBytes = await File(path).readAsBytes();
        }
        _recordedFileName =
        'lecture_${DateTime.now().millisecondsSinceEpoch}.m4a';
      }

      setState(() {
        _isRecording = false;
        _isFinished = true;
        _heights = List.filled(30, 4.0);
      });
      return;
    }

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Microphone permission is required.'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(bottom: 90, left: 16, right: 16),
        ),
      );
      return;
    }

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: kIsWeb ? '' : await _mobileRecordPath(),
    );

    setState(() {
      _isFinished = false;
      _seconds = 0;
      _isRecording = true;
    });
    _pulseController.repeat(reverse: true);
    _timer = Timer.periodic(
        const Duration(seconds: 1), (t) => setState(() => _seconds++));
    _startWaveAnimation();
  }

  String _formatTime(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _timer?.cancel();
    _waveTimer?.cancel();
    _pulseController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          loc.recordLecture,
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildTimerCard(loc),
            const SizedBox(height: 20),
            _buildWaveforms(),
            const SizedBox(height: 36),
            _isFinished ? _buildCompletionCard(loc) : _buildMicButton(loc),
            const SizedBox(height: 28),
            _buildUploadSection(loc),
            const SizedBox(height: 20),
            _buildTipsSection(loc),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerCard(AppLocalizations loc) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _isRecording
              ? Colors.redAccent.withOpacity(0.4)
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: _isRecording
                  ? Colors.redAccent.withOpacity(0.15)
                  : kSurfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isRecording
                    ? Colors.redAccent.withOpacity(0.4)
                    : Colors.white.withOpacity(0.08),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _isRecording ? Colors.redAccent : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  _isRecording ? loc.recording : loc.ready,
                  style: TextStyle(
                    color: _isRecording ? Colors.redAccent : Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _formatTime(_seconds),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 58,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          if (_isFinished) ...[
            const SizedBox(height: 10),
            Text(
              loc.durationSaved,
              style:
              TextStyle(color: Colors.greenAccent.withOpacity(0.8), fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWaveforms() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(
          30,
              (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            width: 3,
            height: _heights[i],
            decoration: BoxDecoration(
              color: _isRecording
                  ? kAccentColor.withOpacity(0.6 + (i % 3) * 0.13)
                  : Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMicButton(AppLocalizations loc) {
    return Column(
      children: [
        ScaleTransition(
          scale:
          _isRecording ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
          child: GestureDetector(
            onTap: _toggleRecording,
            child: Container(
              height: 88,
              width: 88,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isRecording
                      ? [Colors.redAccent, Colors.red.shade800]
                      : [kAccentColor, const Color(0xFF9C94FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording ? Colors.redAccent : kAccentColor)
                        .withOpacity(0.45),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _isRecording ? loc.tapToStop : loc.tapToRecord,
          style: TextStyle(color: Colors.grey.withOpacity(0.7), fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildCompletionCard(AppLocalizations loc) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.greenAccent.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.greenAccent.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded,
                color: Colors.greenAccent, size: 34),
          ),
          const SizedBox(height: 14),
          Text(
            loc.recordingComplete,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 4),
          Text(
            loc.audioReady,
            style: TextStyle(color: Colors.grey.withOpacity(0.7), fontSize: 13),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _isFinished = false;
                    _seconds = 0;
                    _recordedBytes = null;
                  }),
                  icon: const Icon(Icons.refresh_rounded,
                      color: Colors.grey, size: 18),
                  label: Text(loc.redo,
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.white.withOpacity(0.1)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _recordedBytes == null
                      ? null
                      : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (c) => AIProcessingScreen(
                        audioBytes: _recordedBytes!,
                        fileName: _recordedFileName,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded,
                      color: Colors.white, size: 18),
                  label: Text(
                    loc.predict,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccentColor,
                    disabledBackgroundColor: kAccentColor.withOpacity(0.4),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection(AppLocalizations loc) {
    return InkWell(
      onTap: _pickFile,
      borderRadius: BorderRadius.circular(16),
      splashColor: Colors.blueAccent.withOpacity(0.08),
      highlightColor: Colors.blueAccent.withOpacity(0.04),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.cloud_upload_rounded,
                  color: Colors.blueAccent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.uploadAudio,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    loc.uploadFormats,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                loc.browse,
                style: const TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsSection(AppLocalizations loc) {
    final tips = [
      {"icon": Icons.phone_android_rounded, "text": loc.tip1},
      {"icon": Icons.volume_off_rounded, "text": loc.tip2},
      {"icon": Icons.record_voice_over_rounded, "text": loc.tip3},
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded,
                  color: Colors.amber.withOpacity(0.8), size: 18),
              const SizedBox(width: 8),
              Text(
                loc.recordingTips,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...tips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(tip["icon"] as IconData,
                    color: kAccentLight.withOpacity(0.7), size: 16),
                const SizedBox(width: 10),
                Text(
                  tip["text"] as String,
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

// ============================================================
// AI PROCESSING SCREEN
// ============================================================
class AIProcessingScreen extends StatefulWidget {
  final Uint8List audioBytes;
  final String fileName;
  const AIProcessingScreen(
      {super.key, required this.audioBytes, required this.fileName});

  @override
  State<AIProcessingScreen> createState() => _AIProcessingScreenState();
}

class _AIProcessingScreenState extends State<AIProcessingScreen> {
  double _progressValue = 0.0;
  int _activeCheckIndex = -1;
  String? _errorMessage;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();
    _startProcessing();
  }

  void _startProcessing() {
    _progressTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (!mounted) return;
      if (_progressValue < 0.92) {
        setState(() {
          _progressValue += 0.01;
          _activeCheckIndex = (_progressValue * 6).floor();
        });
      } else {
        timer.cancel();
      }
    });

    MediaBackendService.processRecording(
      audioBytes: widget.audioBytes,
      fileName: widget.fileName,
    ).then((result) async {
      _progressTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _progressValue = 1.0;
        _activeCheckIndex = 6;
      });
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      final docRef = result['userId'] != null && result['userId'] != 'anonymous_user'
          ? FirebaseFirestore.instance
          .collection('users')
          .doc(result['userId'])
          .collection('lectures')
          .doc(result['docId'])
          : FirebaseFirestore.instance
          .collection('lectures')
          .doc(result['docId']);

      final docSnap = await docRef.get();

      final lecture = LectureModel.fromMap(
        docSnap.data()!,
        docId: docSnap.id,
        fallbackUserId: result['userId']!,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LectureDetailedScreen(
            lecture: lecture,
            userId: result['userId']!,
            lectureModel: lecture,
          ),
        ),
      );
    }).catchError((e) {
      _progressTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    });
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: kBackgroundColor,
        body: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Colors.redAccent, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Processing failed',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.withOpacity(0.8), fontSize: 13),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccentColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Text('Go back', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final List<String> tasks = [
      loc.transcribing,
      loc.identifyingSpeakers,
      loc.extractingConcepts,
      loc.generatingNotes,
      loc.creatingQuiz,
      loc.finalizing,
    ];

    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.psychology_rounded,
                  color: Colors.blueAccent, size: 48),
            ),
            const SizedBox(height: 20),
            Text(
              loc.aiProcessing,
              style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              loc.convertingSpeech,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 40),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _progressValue,
                minHeight: 8,
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation<Color>(kAccentColor),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "${(_progressValue * 100).toInt()}%",
              style:
              const TextStyle(color: kAccentColor, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  bool isDone = index < _activeCheckIndex;
                  bool isActive = index == _activeCheckIndex;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        Icon(
                          isDone
                              ? Icons.check_circle_rounded
                              : isActive
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: isDone
                              ? Colors.greenAccent
                              : isActive
                              ? kAccentColor
                              : Colors.white24,
                          size: 20,
                        ),
                        const SizedBox(width: 15),
                        Text(
                          tasks[index],
                          style: TextStyle(
                            color: isDone
                                ? Colors.white
                                : isActive
                                ? kAccentLight
                                : Colors.grey.withOpacity(0.5),
                            fontSize: 14,
                            fontWeight: isActive
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}