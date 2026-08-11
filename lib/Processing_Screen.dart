import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:study_flowproject/LectureDetailed_Screen.dart' hide LectureDetailedScreen;
import 'Detail_Screen.dart';
import 'Lecture_Model.dart';
import 'Library_Screen.dart';
import 'l10n/app_localizations.dart';

// --- THEME COLORS ---
const kBackgroundColor = Color(0xFF0F111A);
const kCardColor = Color(0xFF1A1F2E);
const kAccentColor = Color(0xFF6C63FF);
const kAccentLight = Color(0xFF8B85FF);
const kSurfaceColor = Color(0xFF242938);

// ============================================================
// PRODUCTION CLOUD STORAGE & BACKEND SERVICE (GROQ PIPELINE)
// ============================================================
class MediaBackendService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Cloudinary Configurations
  final String cloudinaryCloudName = "xebbpq2v";
  final String uploadPreset = "Study_flow vision";

  // Groq API Key Configuration

  final apiKey = dotenv.env['PROCESSING'];

  // Pexels API Key Configuration
  final String pexelsApiKey = "YOUR_PEXELS_API_KEY_HERE";

  // Network-independent fallback image builder
  String _seedFallbackImage(String seed) {
    final safeSeed =
    Uri.encodeComponent(seed.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-'));
    return 'https://picsum.photos/seed/$safeSeed/800/400';
  }

  Future<String?> uploadToCloudinary(Uint8List bytes, String fileName) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.cloudinary.com/v1_1/$cloudinaryCloudName/upload'),
      );

      request.fields['upload_preset'] = uploadPreset;
      request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var jsonResponse = jsonDecode(responseData);
        return jsonResponse['secure_url'];
      } else {
        debugPrint("Cloudinary Upload Error Status: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      debugPrint("Cloudinary Fatal Exception: $e");
      return null;
    }
  }

  Future<String> createInitialLectureDoc({required String userId}) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('lectures')
          .add({
        'title': 'Processing...',
        'subject': 'Processing...',
        'url': '',
        'type': 'audio_recording',
        'status': 'uploaded',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      debugPrint("Firestore Data Storage Error: $e");
      rethrow;
    }
  }

  Future<void> updateStatus(String userId, String docId, String status) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('lectures')
        .doc(docId)
        .update({'status': status});
  }

  // Step 1: Groq Whisper API - Audio se Text nikalne ke liye
  Future<String> convertAudioToTextGroq(Uint8List audioBytes, String fileName) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.groq.com/openai/v1/audio/transcriptions'),
    );

    request.headers['Authorization'] = 'Bearer $apiKey';
    request.fields['model'] = 'whisper-large-v3';
    request.files.add(http.MultipartFile.fromBytes('file', audioBytes, filename: fileName));

    var response = await request.send();
    if (response.statusCode != 200) {
      var errBody = await response.stream.bytesToString();
      throw Exception("Groq Whisper Error: ${response.statusCode} - $errBody");
    }

    var resData = await response.stream.bytesToString();
    var jsonRes = jsonDecode(resData);
    return jsonRes['text'] ?? '';
  }

  // Step 2: Groq Llama 3 API - Text se Structured JSON Notes banane ke liye
  Future<Map<String, dynamic>> analyzeTextWithGroqLlama(String transcriptText) async {
    final response = await http.post(
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        "model": "llama-3.1-8b-instant",
        "response_format": {"type": "json_object"},
        "messages": [
          {
            "role": "system",
            "content": "You are a helpful assistant that outputs only valid JSON based on the exact schema requested."
          },
          {
            "role": "user",
            "content": """
IMPORTANT: Respond ONLY in English, regardless of what language the transcript below is in. Translate/generate all output fields (title, subject, explanation, notes, keywords, definitions, transcript) in English only.

Analyze this lecture transcript and identify its core topic — even if the transcript is very short (just a sentence or two).

IMPORTANT: Do not limit yourself to only what was literally said. Once you identify the topic, generate COMPREHENSIVE study material by drawing on real, accurate knowledge about that topic — the way a good teacher would expand a short verbal mention into a full lesson. This must be genuine educational content about the real topic, not generic filler or fabricated unrelated facts.

Rules:
- notes: minimum 6-8 detailed key points explaining the topic thoroughly (no formulas/equations, plain word explanations only)
- keywords: minimum 6 relevant terms related to the topic. Order them from MOST visually concrete/searchable (e.g. "solar system", "human heart", "guitar") to most abstract, since the first 1-2 keywords will be used to search a stock photo library for the lecture banner image.
- definitions: minimum 4 entries defining the most important terms/keywords, 1-2 sentences each
- transcript: expand the raw transcript into a natural speaker-labeled dialogue ("Lecturer" / "Laiba Sabir"), with incremental timestamps

Return ONLY valid JSON in this exact schema:
{
  "title": "short descriptive lecture title",
  "subject": "detected subject/topic area",
  "explanation": "a clear summary explanation of the lecture content",
  "notes": ["...", "...", "...", "...", "...", "..."],
  "keywords": ["...", "...", "...", "...", "...", "..."],
  "definitions": [{"term": "...", "definition": "..."}],
  "transcript": [{"speaker": "Lecturer", "time": "0:00", "text": "..."}]
}

Transcript:
$transcriptText
"""
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Groq Llama Error: ${response.statusCode} - ${response.body}");
    }

    final data = jsonDecode(response.body);
    String rawText = data['choices'][0]['message']['content'].toString().trim();
    return jsonDecode(rawText);
  }

  // Step 3: Pexels API
  Future<String> fetchImageFromPexels({
    required List<String> keywords,
    required String subject,
    required String title,
  }) async {
    String query = keywords.isNotEmpty
        ? keywords.first
        : (subject.trim().isNotEmpty ? subject : title);

    if (query.trim().isEmpty) query = "study education";

    if (pexelsApiKey.isEmpty || pexelsApiKey == "YOUR_PEXELS_API_KEY_HERE") {
      debugPrint("Pexels API key missing — using seed fallback image.");
      return _seedFallbackImage(query);
    }

    try {
      final uri = Uri.parse(
        'https://api.pexels.com/v1/search?query=${Uri.encodeComponent(query)}&per_page=1&orientation=landscape',
      );

      final response = await http.get(
        uri,
        headers: {'Authorization': pexelsApiKey},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List photos = data['photos'] ?? [];

        if (photos.isNotEmpty) {
          final String? photoUrl = photos[0]['src']?['landscape'] ??
              photos[0]['src']?['large'] ??
              photos[0]['src']?['original'];

          if (photoUrl != null && photoUrl.isNotEmpty) {
            return photoUrl;
          }
        }

        if (keywords.length > 1) {
          return fetchImageFromPexels(
            keywords: keywords.sublist(1),
            subject: subject,
            title: title,
          );
        }

        debugPrint("Pexels: no results for '$query' — using seed fallback.");
        return _seedFallbackImage(query);
      } else {
        debugPrint("Pexels Error Status: ${response.statusCode} - ${response.body}");
        return _seedFallbackImage(query);
      }
    } catch (e) {
      debugPrint("Pexels Fatal Exception: $e");
      return _seedFallbackImage(query);
    }
  }
}

// ============================================================
// RECORD SCREEN
// ============================================================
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

  final AudioRecorder _audioRecorder = AudioRecorder();
  Uint8List? _activeBytes;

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

  Future<void> _pickFile() async {
    final loc = AppLocalizations.of(context)!;
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a'],
        withData: true,
      );
      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _activeBytes = result.files.single.bytes;
          _isFinished = true;
        });

        String fileName = result.files.single.name;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(children: [
              const Icon(Icons.music_note, color: kAccentLight, size: 18),
              const SizedBox(width: 10),
              Text("${loc.selected}: $fileName"),
            ]),
            backgroundColor: kSurfaceColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      debugPrint("File picking error: $e");
    }
  }

  void _startWaveAnimation() {
    _waveTimer?.cancel();
    _waveTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (_isRecording && mounted) {
        setState(() {
          _heights = List.generate(30, (index) => (Random().nextInt(40) + 8).toDouble());
        });
      }
    });
  }

  void _toggleRecording() async {
    HapticFeedback.mediumImpact();

    if (_isRecording) {
      final String? path = await _audioRecorder.stop();
      _timer?.cancel();
      _waveTimer?.cancel();
      _pulseController.stop();
      _pulseController.reset();

      Uint8List? bytes;
      if (path != null) {
        final response = await http.get(Uri.parse(path));
        bytes = response.bodyBytes;
      }

      setState(() {
        _isRecording = false;
        _isFinished = true;
        _heights = List.filled(30, 4.0);
        _activeBytes = bytes;
      });
    } else {
      try {
        if (await _audioRecorder.hasPermission()) {
          await _audioRecorder.start(
            const RecordConfig(encoder: AudioEncoder.aacLc),
            path: 'recording_${DateTime.now().millisecondsSinceEpoch}.m4a',
          );

          setState(() {
            _isFinished = false;
            _seconds = 0;
            _isRecording = true;
            _pulseController.repeat(reverse: true);
            _timer = Timer.periodic(const Duration(seconds: 1), (t) => setState(() => _seconds++));
          });

          _startWaveAnimation();
        }
      } catch (e) {
        debugPrint("Mic Hardware Initiation Error: $e");
      }
    }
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
    _audioRecorder.dispose();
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
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
          color: _isRecording ? Colors.redAccent.withOpacity(0.4) : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: _isRecording ? Colors.redAccent.withOpacity(0.15) : kSurfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isRecording ? Colors.redAccent.withOpacity(0.4) : Colors.white.withOpacity(0.08),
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
              style: TextStyle(color: Colors.greenAccent.withOpacity(0.8), fontSize: 13),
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
              color: _isRecording ? kAccentColor.withOpacity(0.6 + (i % 3) * 0.13) : Colors.white.withOpacity(0.08),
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
          scale: _isRecording ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
          child: GestureDetector(
            onTap: _toggleRecording,
            child: Container(
              height: 88,
              width: 88,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isRecording ? [Colors.redAccent, Colors.red.shade800] : [kAccentColor, const Color(0xFF9C94FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording ? Colors.redAccent : kAccentColor).withOpacity(0.45),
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
            child: const Icon(Icons.check_rounded, color: Colors.greenAccent, size: 34),
          ),
          const SizedBox(height: 14),
          Text(
            loc.recordingComplete,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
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
                    _activeBytes = null;
                  }),
                  icon: const Icon(Icons.refresh_rounded, color: Colors.grey, size: 18),
                  label: Text(loc.redo, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.white.withOpacity(0.1)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_activeBytes != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (c) => AIProcessingScreen(
                            audioBytes: _activeBytes!,
                            userId: "laiba_sabir_production",
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
                  label: Text(loc.predict, style: const TextStyle(color: Colors.white, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAccentColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
              child: const Icon(Icons.cloud_upload_rounded, color: Colors.blueAccent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.uploadAudio,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                loc.browse,
                style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold),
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
              Icon(Icons.lightbulb_outline_rounded, color: Colors.amber.withOpacity(0.8), size: 18),
              const SizedBox(width: 8),
              Text(
                loc.recordingTips,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...tips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(tip["icon"] as IconData, color: kAccentLight.withOpacity(0.7), size: 16),
                const SizedBox(width: 10),
                Text(
                  tip["text"] as String,
                  style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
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
// ANIMATED CHECKLIST AI PROCESSING SCREEN
// ============================================================
class AIProcessingScreen extends StatefulWidget {
  final Uint8List audioBytes;
  final String userId;

  const AIProcessingScreen({
    super.key,
    required this.audioBytes,
    required this.userId,
  });

  @override
  State<AIProcessingScreen> createState() => _AIProcessingScreenState();
}

class _AIProcessingScreenState extends State<AIProcessingScreen> {
  final MediaBackendService _backendService = MediaBackendService();

  double _progressValue = 0.0;
  int _secondsElapsed = 0;
  Timer? _timer;

  final List<Map<String, dynamic>> _processingSteps = [
    {'title': 'Initializing Storage & User Session', 'status': 'pending'},
    {'title': 'Uploading Audio File to Cloud Storage', 'status': 'pending'},
    {'title': 'Transcribing Audio with Speech-to-Text AI', 'status': 'pending'},
    {'title': 'Generating Notes, Keywords & Definitions', 'status': 'pending'},
    {'title': 'Fetching Topic Banner & Finalizing Material', 'status': 'pending'},
  ];

  @override
  void initState() {
    super.initState();
    _startTimer();
    _executeAudioPipeline();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  void _updateStepStatus(int stepIndex, double progress) {
    if (!mounted) return;
    setState(() {
      _progressValue = progress;
      for (int i = 0; i < _processingSteps.length; i++) {
        if (i < stepIndex) {
          _processingSteps[i]['status'] = 'completed';
        } else if (i == stepIndex) {
          _processingSteps[i]['status'] = 'in_progress';
        } else {
          _processingSteps[i]['status'] = 'pending';
        }
      }
    });
  }

  Future<void> _executeAudioPipeline() async {
    String? docId;
    final fileName = 'recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

    try {
      // Step 1: Initial doc setup
      _updateStepStatus(0, 0.10);
      docId = await _backendService.createInitialLectureDoc(userId: widget.userId);

      // Step 2: Cloudinary upload
      _updateStepStatus(1, 0.30);
      final secureUrl = await _backendService.uploadToCloudinary(widget.audioBytes, fileName);
      if (secureUrl == null) throw Exception("Cloudinary Upload Failed");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('lectures')
          .doc(docId)
          .update({'url': secureUrl, 'status': 'transcribing'});

      // Step 3: Transcription
      _updateStepStatus(2, 0.55);
      String rawTranscript = await _backendService.convertAudioToTextGroq(widget.audioBytes, fileName);

      // Step 4: Groq AI Notes & Material Generation
      _updateStepStatus(3, 0.80);
      final aiResult = await _backendService.analyzeTextWithGroqLlama(rawTranscript);

      final List<String> parsedNotes = List<String>.from(aiResult['notes'] ?? []);
      final List<String> parsedKeywords = List<String>.from(aiResult['keywords'] ?? []);
      final String parsedSubject = aiResult['subject'] ?? 'General';
      final String parsedTitle = aiResult['title'] ?? 'Untitled Lecture';

      final List<Map<String, dynamic>> firestoreDefinitions =
      List<Map<String, dynamic>>.from(aiResult['definitions'] ?? []);
      final List<Map<String, dynamic>> firestoreTranscript =
      List<Map<String, dynamic>>.from(aiResult['transcript'] ?? []);

      final List<Map<String, String>> modelDefinitions = firestoreDefinitions
          .map((e) => e.map((key, value) => MapEntry(key, value.toString())))
          .toList();
      final List<Map<String, String>> modelTranscript = firestoreTranscript
          .map((e) => e.map((key, value) => MapEntry(key, value.toString())))
          .toList();

      // Step 5: Pexels Image Fetch
      _updateStepStatus(4, 0.95);
      final String imageUrl = await _backendService.fetchImageFromPexels(
        keywords: parsedKeywords,
        subject: parsedSubject,
        title: parsedTitle,
      );

      // Save complete details in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('lectures')
          .doc(docId)
          .update({
        'userId': widget.userId,
        'title': parsedTitle,
        'subject': parsedSubject,
        'explanation': aiResult['explanation'] ?? '',
        'notes': parsedNotes,
        'keywords': parsedKeywords,
        'definitions': firestoreDefinitions,
        'transcript': firestoreTranscript,
        'image': imageUrl,
        'status': 'completed',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() {
          _progressValue = 1.0;
          for (var step in _processingSteps) {
            step['status'] = 'completed';
          }
        });
      }

      LectureModel completedModel = LectureModel(
        id: docId,
        userId: widget.userId,
        title: parsedTitle,
        subject: parsedSubject,
        explanation: aiResult['explanation'] ?? '',
        formula: '',
        notes: parsedNotes,
        keywords: parsedKeywords,
        definitions: modelDefinitions,
        transcript: modelTranscript,
        image: imageUrl,
      );

      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LectureDetailedScreen(
              lectureModel: completedModel,
              userId: widget.userId,
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint("Pipeline Error: $e");
      _timer?.cancel();
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext ctx) {
            return AlertDialog(
              backgroundColor: kCardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.redAccent),
                  SizedBox(width: 10),
                  Text("Processing Error", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Text(
                e.toString().replaceAll('Exception:', ''),
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                  },
                  child: const Text("OK", style: TextStyle(color: kAccentColor)),
                ),
              ],
            );
          },
        );
      }
    }
  }

  String _formatElapsedTime(int seconds) {
    int m = seconds ~/ 60;
    int s = seconds % 60;
    return "${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int percentage = (_progressValue * 100).toInt();

    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Processing Lecture",
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text("Generating AI study resources...", style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: kSurfaceColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kAccentColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer_outlined, color: kAccentLight, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          _formatElapsedTime(_secondsElapsed),
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Overall Progress", style: TextStyle(color: Colors.grey.shade300, fontSize: 14)),
                  Text("$percentage%", style: const TextStyle(color: kAccentLight, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _progressValue,
                  minHeight: 12,
                  backgroundColor: kSurfaceColor,
                  valueColor: const AlwaysStoppedAnimation<Color>(kAccentColor),
                ),
              ),
              const SizedBox(height: 40),
              const Text("Pipeline Checklist", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: _processingSteps.length,
                  separatorBuilder: (c, i) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final step = _processingSteps[index];
                    final String status = step['status'];

                    Widget leadWidget;
                    Color itemColor;

                    if (status == 'completed') {
                      leadWidget = const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 24);
                      itemColor = Colors.white;
                    } else if (status == 'in_progress') {
                      leadWidget = const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(kAccentLight),
                        ),
                      );
                      itemColor = kAccentLight;
                    } else {
                      leadWidget = Icon(Icons.radio_button_unchecked, color: Colors.grey.shade600, size: 24);
                      itemColor = Colors.grey.shade600;
                    }

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kCardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: status == 'in_progress' ? kAccentColor.withOpacity(0.5) : Colors.white.withOpacity(0.05),
                        ),
                      ),
                      child: Row(
                        children: [
                          leadWidget,
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              step['title'],
                              style: TextStyle(
                                color: itemColor,
                                fontSize: 14,
                                fontWeight: status == 'in_progress' ? FontWeight.bold : FontWeight.normal,
                              ),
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
      ),
    );
  }
}