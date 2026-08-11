import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show Uint8List, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'Detail_Screen.dart';
import 'Home_Screen.dart';
import 'Lecture_Model.dart';
import 'Library_Screen.dart' hide LectureDetailedScreen;
import 'l10n/app_localizations.dart';

// ==========================================
// CENTRAL APP COLORS PALETTE
// ==========================================
abstract class AppColors {
  // Brand & Accent Colors
  static const Color accent = Color(0xFF6C63FF);
  static const Color accentLight = Color(0xFF8B85FF);

  // Status & Dynamic Feedback Colors
  static const Color recordingActive = Color(0xFFFF5252);
  static const Color recordingActiveBg = Color(0x26FF5252);
  static const Color success = Color(0xFF69F0AE);
  static const Color uploadBlue = Color(0xFF448AFF);
  static const Color warning = Color(0xFFFFC107);

  // Dark Theme Palette
  static const Color darkBackground = Color(0xFF0F111A);
  static const Color darkCard = Color(0xFF1A1F2E);
  static const Color darkSurface = Color(0xFF242938);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFA0A5B5);

  // Light Theme Palette
  static const Color lightBackground = Color(0xFFF4F6FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFE5E9F0);
  static const Color lightTextPrimary = Color(0xFF1A1F2E);
  static const Color lightTextSecondary = Color(0xFF6E758A);

  // Default / Legacy Mappings
  static const Color backgroundColor = darkBackground;
  static const Color cardColor = darkCard;
  static const Color surface = darkSurface;
  static const Color cyanAccent = Color(0xFF4DD0E1);
  static const Color purpleNumberBox = Color(0xFF6366F1);
  static const Color cardBorder = Color(0x1AFFFFFF);
  static const Color exportBg = Color(0xFF111827);
  static const Color btnColor = Color(0xFF7B39FD);
}

// ==========================================
// RESULT SCREEN WIDGET
// ==========================================
class ResultScreen extends StatefulWidget {
  final Object? imageSource; // File path (String) or Web bytes (Uint8List)
  final LectureModel? initialModel;
  final LectureModel? customSnapNotes;

  const ResultScreen({
    super.key,
    this.imageSource,
    this.initialModel,
    this.customSnapNotes,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  // 🔑 Groq API Key
  static const String _groqApiKey =
      "";

  // 🔑 Unsplash Access Key
  static const String _unsplashAccessKey = "YOUR_UNSPLASH_ACCESS_KEY";

  bool _isLoading = true;
  String? _errorMessage;
  String _rawOcrText = ""; // Raw OCR Text holder

  late LectureModel _activeLectureModel;
  List<LectureModel> _extractedNotesList = [];

  @override
  void initState() {
    super.initState();
    _activeLectureModel = widget.initialModel ??
        widget.customSnapNotes ??
        LectureModel(
          title: "Processing Note...",
          subject: "General",
          explanation: "Extracting details from image...",
          formula: '',
          notes: [],
          keywords: [],
          image: '',
        );

    _processImageWithGroq();
  }

  // ==========================================
  // 🖼️ UNSPLASH BANNER IMAGE FETCH
  // ==========================================
  Future<String> _fetchBannerImage(String keyword) async {
    try {
      final uri = Uri.parse(
        'https://api.unsplash.com/search/photos?query=${Uri.encodeComponent(keyword)}&per_page=1&client_id=$_unsplashAccessKey',
      );
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final results = data['results'] as List;
        if (results.isNotEmpty) {
          return results[0]['urls']['regular'];
        }
      } else {
        debugPrint("Unsplash Error: ${res.statusCode} - ${res.body}");
      }
    } catch (e) {
      debugPrint("Unsplash Fetch Exception: $e");
    }
    return '';
  }

  // ==========================================
  // ⚡ GROQ AI + FIRESTORE SAVE LOGIC
  // ==========================================
  Future<void> _processImageWithGroq() async {
    if (widget.imageSource == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = "No image source provided.";
      });
      return;
    }

    try {
      String rawExtractedText = "";
      Map<String, dynamic> parsedData;

      if (kIsWeb) {
        final bytes = widget.imageSource as Uint8List;
        final base64Image = base64Encode(bytes);

        final visionResponse = await http.post(
          Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
          headers: {
            "Authorization": "Bearer $_groqApiKey",
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            "model": "qwen/qwen3.6-27b",
            "response_format": {"type": "json_object"},
            "messages": [
              {
                "role": "user",
                "content": [
                  {
                    "type": "text",
                    "text": '''
                    You are an educational AI assistant. Read the text in this scanned image (OCR) and build study notes from it.
                    If the text is short or unclear, identify the core topic and generate 3-4 detailed educational subtopics yourself.

                    Also generate "key_notes": exactly 3-4 short, clear bullet-point style key notes summarizing the topic (plain text, no formulas).
                    Also generate "banner_keyword": 1-3 simple words describing the topic visually, suitable for an image search (e.g. "human heart", "chemical reactions", "algebra equations").

                    Return STRICTLY valid JSON:
                    {
                      "raw_text": "the exact text you read from the image",
                      "main_title": "Clear Main Topic Title",
                      "subject": "Subject Name",
                      "key_notes": ["...", "...", "...", "..."],
                      "banner_keyword": "...",
                      "topics": [
                        {"title": "Subtopic Title", "explanation": "Detailed explanation"}
                      ]
                    }
                    '''
                  },
                  {
                    "type": "image_url",
                    "image_url": {"url": "data:image/jpeg;base64,$base64Image"}
                  }
                ]
              }
            ]
          }),
        );

        if (visionResponse.statusCode != 200) {
          throw Exception(
              "Groq Vision Error (${visionResponse.statusCode}): ${visionResponse.body}");
        }

        final visionData = jsonDecode(visionResponse.body);
        final rawJsonContent = visionData['choices'][0]['message']['content'];
        parsedData = jsonDecode(rawJsonContent);
        rawExtractedText = parsedData['raw_text']?.toString().trim() ?? '';
      } else {
        final inputImage =
        InputImage.fromFilePath(widget.imageSource as String);
        final textRecognizer =
        TextRecognizer(script: TextRecognitionScript.latin);
        final recognizedText = await textRecognizer.processImage(inputImage);
        await textRecognizer.close();

        rawExtractedText = recognizedText.text.trim();
        if (rawExtractedText.isEmpty) {
          rawExtractedText = "General Educational Study Notes";
        }

        final response = await http.post(
          Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
          headers: {
            "Authorization": "Bearer $_groqApiKey",
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            "model": "openai/gpt-oss-120b",
            "response_format": {"type": "json_object"},
            "messages": [
              {
                "role": "system",
                "content": '''
                You are an educational AI assistant. You analyze OCR extracted text from scanned study notes.

                CRITICAL INSTRUCTION:
                If the input text is short, incomplete, or contains very few words/headings, do NOT return empty data.
                Instead, identify the core topic/subject from the text and GENERATE AT LEAST 3 to 4 detailed educational subtopics and explanations related to that concept.
                Ensure the UI is always filled with rich, high-quality educational notes.

                Also generate "key_notes": exactly 3-4 concise bullet-point style key notes summarizing the topic (plain text, no formulas).
                Also generate "banner_keyword": 1-3 simple words describing the topic visually, suitable for an image search (e.g. "human heart", "chemical reactions", "algebra equations").

                Output MUST be strictly valid JSON in this exact structure:
                {
                  "main_title": "Clear Main Topic Title",
                  "subject": "Subject Name",
                  "key_notes": ["...", "...", "...", "..."],
                  "banner_keyword": "...",
                  "topics": [
                    {
                      "title": "Subtopic Title 1",
                      "explanation": "Detailed, high-quality educational explanation for this point."
                    },
                    {
                      "title": "Subtopic Title 2",
                      "explanation": "Detailed, high-quality educational explanation for this point."
                    },
                    {
                      "title": "Subtopic Title 3",
                      "explanation": "Detailed, high-quality educational explanation for this point."
                    }
                  ]
                }
                '''
              },
              {
                "role": "user",
                "content":
                "Analyze and build notes from this scanned text:\n\n$rawExtractedText"
              }
            ]
          }),
        );

        if (response.statusCode != 200) {
          throw Exception(
              "Groq API Error (${response.statusCode}): ${response.body}");
        }

        final resData = jsonDecode(response.body);
        final rawJsonContent = resData['choices'][0]['message']['content'];
        parsedData = jsonDecode(rawJsonContent);
      }

      _rawOcrText = rawExtractedText;

      final List<String> keyNotes = parsedData['key_notes'] != null
          ? List<String>.from(parsedData['key_notes'])
          : <String>[];

      final bannerKeyword = (parsedData['banner_keyword'] ??
          parsedData['subject'] ??
          parsedData['main_title'] ??
          'study')
          .toString();
      final bannerUrl = await _fetchBannerImage(bannerKeyword);

      List<LectureModel> tempTopicsList = [];

      if (parsedData['topics'] != null && parsedData['topics'] is List) {
        for (var item in parsedData['topics']) {
          tempTopicsList.add(
            LectureModel(
              title: item['title'] ?? 'Key Point',
              subject: parsedData['subject'] ?? 'General',
              explanation:
              item['explanation'] ?? 'Details extracted from notes.',
              transcript: rawExtractedText,
              formula: '',
              notes: keyNotes,
              keywords: [],
              image: bannerUrl,
            ),
          );
        }
      }

      if (tempTopicsList.isEmpty) {
        tempTopicsList.add(
          LectureModel(
            title: parsedData['main_title'] ?? 'Key Concept Overview',
            subject: parsedData['subject'] ?? 'General',
            explanation: rawExtractedText,
            transcript: rawExtractedText,
            formula: '',
            notes: keyNotes,
            keywords: [],
            image: bannerUrl,
          ),
        );
      }

      LectureModel finalMainModel = LectureModel(
        title: parsedData['main_title'] ?? 'Scanned Study Notes',
        subject: parsedData['subject'] ?? 'General Studies',
        explanation: tempTopicsList.first.explanation,
        transcript: rawExtractedText,
        formula: '',
        notes: keyNotes,
        keywords: [],
        image: bannerUrl,
      );

      await _saveNotesToFirestore(
          finalMainModel, tempTopicsList, rawExtractedText);

      if (mounted) {
        setState(() {
          _activeLectureModel = finalMainModel;
          _extractedNotesList = tempTopicsList;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Processing Error: ${e.toString()}";
        });
      }
      debugPrint("Groq Processing Error: $e");
    }
  }

  Future<void> _saveNotesToFirestore(LectureModel mainModel,
      List<LectureModel> topics, String rawOcrText) async {
    try {
      await FirebaseFirestore.instance.collection('notes').add({
        'title': mainModel.title,
        'subject': mainModel.subject,
        'rawOcrText': rawOcrText,
        'image': mainModel.image,
        'notes': mainModel.notes,
        'createdAt': FieldValue.serverTimestamp(),
        'topics': topics
            .map((t) => {
          'title': t.title,
          'explanation': t.explanation,
        })
            .toList(),
      });
    } catch (e) {
      debugPrint("Firestore Save Error: $e");
    }
  }

  // ==========================================
  // 📤 EXPORT DIALOGS & ACTION LOGIC
  // ==========================================
  Future<void> _performActualExport(String exportType) async {
    final loc = AppLocalizations.of(context)!;

    String combinedText =
        "${_activeLectureModel.title}\nSubject: ${_activeLectureModel.subject}\n\n";
    if (_rawOcrText.isNotEmpty) {
      combinedText +=
      "--- RAW OCR TEXT ---\n$_rawOcrText\n\n--- AI EXTRACTED NOTES ---\n";
    }
    for (var note in _extractedNotesList) {
      combinedText += "• ${note.title}\n${note.explanation}\n\n";
    }

    if (exportType == loc.exportOptionCopy) {
      await Clipboard.setData(ClipboardData(text: combinedText));
    } else if (exportType == loc.exportOptionPdf) {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Padding(
              padding: const pw.EdgeInsets.all(24),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(_activeLectureModel.title,
                      style: pw.TextStyle(
                          fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 10),
                  pw.Text("Subject: ${_activeLectureModel.subject}"),
                  pw.Divider(),
                  pw.SizedBox(height: 15),
                  ..._extractedNotesList.map((item) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 12),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(item.title,
                            style: pw.TextStyle(
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 4),
                        pw.Text(item.explanation),
                      ],
                    ),
                  )),
                ],
              ),
            );
          },
        ),
      );
      await Printing.sharePdf(
          bytes: await pdf.save(),
          filename: '${_activeLectureModel.title}.pdf');
    }
  }

  void _handleExportProcess(
      BuildContext sheetContext, String title, IconData icon, Color iconColor) {
    final loc = AppLocalizations.of(context)!;

    Navigator.of(sheetContext).pop();
    HapticFeedback.lightImpact();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _buildStatusDialog(
        context: ctx,
        icon: icon,
        iconColor: iconColor,
        title: "${loc.exportingTo} $title...",
        subtitle: loc.exportPleaseWait,
        isLoader: true,
        onDismiss: null,
      ),
    );

    _performActualExport(title).then((_) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      Future.delayed(const Duration(milliseconds: 100), () {
        if (!mounted) return;
        HapticFeedback.mediumImpact();
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => _buildStatusDialog(
            context: context,
            icon: Icons.check_circle_rounded,
            iconColor: AppColors.success,
            title: loc.exportSuccess,
            subtitle: "${loc.exportSavedTo} $title.",
            isLoader: false,
            onDismiss: () => Navigator.of(ctx).pop(),
          ),
        );
      });
    }).catchError((err) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
    });
  }

  Widget _buildStatusDialog({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isLoader,
    required VoidCallback? onDismiss,
  }) {
    final loc = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: AppColors.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isLoader
                ? AppColors.cardBorder
                : AppColors.success.withOpacity(0.3),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 30),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white54, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 24),
            if (isLoader)
              const LinearProgressIndicator(
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.btnColor),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onDismiss,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.btnColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(loc.awesome,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showExportOptions() {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.exportBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, 16, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(10))),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.exportNotes,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close,
                            color: Colors.white54, size: 20)),
                  ],
                ),
                const SizedBox(height: 15),
                _exportTile(
                    sheetContext,
                    loc.exportOptionGoogleDrive,
                    loc.exportOptionGoogleDriveSub,
                    Icons.add_to_drive,
                    Colors.blue),
                _exportTile(sheetContext, loc.exportOptionNotion,
                    loc.exportOptionNotionSub, Icons.notes, Colors.white),
                _exportTile(
                    sheetContext,
                    loc.exportOptionPdf,
                    loc.exportOptionPdfSub,
                    Icons.picture_as_pdf,
                    AppColors.recordingActive),
                _exportTile(
                    sheetContext,
                    loc.exportOptionCopy,
                    loc.exportOptionCopySub,
                    Icons.copy,
                    AppColors.cyanAccent),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _exportTile(BuildContext sheetContext, String title, String sub,
      IconData icon, Color iconColor) {
    return GestureDetector(
      onTap: () => _handleExportProcess(sheetContext, title, icon, iconColor),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                  Text(sub,
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white24, size: 12),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 🧩 NOTE CARD WIDGET (UPDATED TO NAVIGATE TO DETAILSCREEN)
  // ==========================================
  Widget _noteCard(String indexStr, LectureModel note) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        // 🚀 Banner Image wali DetailScreen khulegi
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LectureDetailScreen(
              lecture: note,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.purpleNumberBox,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  indexStr,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note.explanation,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white30, size: 14),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 🎨 BUILD METHOD
  // ==========================================
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          loc.ocrSnapToNotes,
          style: const TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded,
                color: Colors.white, size: 22),
            onPressed: _isLoading ? null : _showExportOptions,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.cyanAccent),
              SizedBox(height: 20),
              Text(
                "Analyzing image with Groq AI...",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        )
            : _errorMessage != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.recordingActive, fontSize: 14),
            ),
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🖼️ Banner Image
              if (_activeLectureModel.image.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    _activeLectureModel.image,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        height: 160,
                        color: AppColors.cardColor,
                        child: const Center(
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.cyanAccent),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        Container(
                          height: 160,
                          color: AppColors.cardColor,
                          child: const Center(
                            child: Icon(
                                Icons.image_not_supported_rounded,
                                color: Colors.white24,
                                size: 32),
                          ),
                        ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Scanned Main Card Container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.edit_note,
                        color: Colors.white, size: 30),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _activeLectureModel.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _activeLectureModel.subject,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // 🔑 Key Notes Bullet Points
              if (_activeLectureModel.notes.isNotEmpty) ...[
                const Text(
                  "Key Notes",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _activeLectureModel.notes
                        .map(
                          (point) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("• ",
                                style: TextStyle(
                                    color: AppColors.cyanAccent,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(
                                point,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 25),
              ],

              // 📋 Extracted Topics / Subtopic Containers Section
              Text(
                loc.extractedNotes,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              // Render Cards mapped to DetailScreen
              ...List.generate(
                _extractedNotesList.length,
                    (index) => _noteCard(
                  "${index + 1}",
                  _extractedNotesList[index],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
