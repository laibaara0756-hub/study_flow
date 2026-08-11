import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'Lecture_Model.dart';
import 'package:study_flowproject/Home_Screen.dart';
import 'package:study_flowproject/Profile_Screen.dart';

import 'l10n/app_localizations.dart';

const kBackgroundColor = Color(0xFF0F111A);
const kCardColor = Color(0xFF1A1F2E);
const kAccentColor = Color(0xFF6C63FF);
const kAccentLight = Color(0xFF8B85FF);
const kSurfaceColor = Color(0xFF242938);

class LectureDetailedScreen extends StatefulWidget {
  final LectureModel lecture;
  const LectureDetailedScreen({super.key, required this.lecture});

  @override
  State<LectureDetailedScreen> createState() => _LectureDetailScreenState();
}

class _LectureDetailScreenState extends State<LectureDetailedScreen> {
  int _currentIndex = 1;

  Future<Uint8List> _buildLecturePdfBytes() async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            widget.lecture.title,
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            widget.lecture.subject,
            style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Summary',
              style:
              pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.Text(widget.lecture.explanation.isNotEmpty
              ? widget.lecture.explanation
              : 'No summary available.'),
          pw.SizedBox(height: 16),
          if (widget.lecture.notes.isNotEmpty) ...[
            pw.Text('Key Points',
                style:
                pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            ...widget.lecture.notes.map(
                  (note) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Bullet(text: note),
              ),
            ),
            pw.SizedBox(height: 16),
          ],
          if (widget.lecture.keywords.isNotEmpty) ...[
            pw.Text('Keywords',
                style:
                pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            pw.Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.lecture.keywords
                  .map((k) => pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey200,
                  borderRadius:
                  const pw.BorderRadius.all(pw.Radius.circular(10)),
                ),
                child: pw.Text(k, style: const pw.TextStyle(fontSize: 10)),
              ))
                  .toList(),
            ),
            pw.SizedBox(height: 16),
          ],
          if (widget.lecture.definitions.isNotEmpty) ...[
            pw.Text('Definitions',
                style:
                pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            ...widget.lecture.definitions.map(
                  (def) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.RichText(
                  text: pw.TextSpan(
                    children: [
                      pw.TextSpan(
                        text: '${def['term'] ?? 'Term'}: ',
                        style:
                        pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.TextSpan(text: def['definition'] ?? ''),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  String get _safeFileName {
    final raw = widget.lecture.title.trim().isNotEmpty
        ? widget.lecture.title.trim()
        : 'lecture';
    return raw.replaceAll(RegExp(r'[^a-zA-Z0-9_\- ]'), '').replaceAll(' ', '_');
  }

  Future<void> _exportAsPdfFile() async {
    final bytes = await _buildLecturePdfBytes();
    await Printing.layoutPdf(
      onLayout: (format) async => bytes,
      name: '$_safeFileName.pdf',
    );
  }

  Future<void> _shareLecturePdf() async {
    final bytes = await _buildLecturePdfBytes();
    await Printing.sharePdf(bytes: bytes, filename: '$_safeFileName.pdf');
  }

  void _showShareOptions() {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        loc.exportNotes,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.grey, size: 20)),
                  ],
                ),
                const SizedBox(height: 4),
                _buildExportTile(
                    sheetContext,
                    Icons.drive_file_rename_outline_rounded,
                    loc.googleDrive,
                    loc.exportAsGoogleDoc,
                    Colors.blue),
                _buildExportTile(sheetContext, Icons.edit_note_rounded,
                    loc.notion, loc.exportAsNotionPage, Colors.white),
                _buildExportTile(sheetContext, Icons.picture_as_pdf_rounded,
                    loc.pdfFile, loc.saveAsPdf, Colors.redAccent),
                _buildExportTile(sheetContext, Icons.copy_rounded,
                    loc.copyText, loc.copyAllNotes, Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExportTile(BuildContext sheetContext, IconData icon,
      String title, String sub, Color iconColor) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontSize: 14)),
      subtitle: Text(sub,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.grey, fontSize: 12)),
      onTap: () async {
        final loc = AppLocalizations.of(context)!;
        Navigator.pop(sheetContext);
        HapticFeedback.lightImpact();

        if (title == loc.copyText) {
          final StringBuffer allNotes = StringBuffer();
          allNotes.writeln("Title: ${widget.lecture.title}");
          allNotes.writeln("Subject: ${widget.lecture.subject}");
          allNotes.writeln("\n--- Summary ---");
          allNotes.writeln(widget.lecture.explanation);
          allNotes.writeln("\n--- Key Points ---");
          for (var note in widget.lecture.notes) {
            allNotes.writeln("• $note");
          }
          Clipboard.setData(ClipboardData(text: allNotes.toString()));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(loc.copiedToClipboard),
              backgroundColor: kSurfaceColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }

        Future<void> Function() action;
        if (title == loc.pdfFile) {
          action = _exportAsPdfFile;
        } else if (title == loc.googleDrive || title == loc.notion) {
          action = _shareLecturePdf;
        } else {
          return;
        }

        await _runExportWithFeedback(
          icon: icon,
          iconColor: iconColor,
          title: title,
          sub: sub,
          loc: loc,
          action: action,
        );
      },
    );
  }

  Future<void> _runExportWithFeedback({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String sub,
    required AppLocalizations loc,
    required Future<void> Function() action,
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          decoration: BoxDecoration(
            color: kCardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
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
                "Exporting to $title...",
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(sub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(
                  minHeight: 4,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(kAccentColor),
                ),
              ),
              const SizedBox(height: 12),
              const Text("Formatting and saving notes...",
                  style: TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
        ),
      ),
    );

    String? errorMessage;
    final stopwatch = Stopwatch()..start();
    try {
      await action();
      final elapsed = stopwatch.elapsedMilliseconds;
      if (elapsed < 1200) {
        await Future.delayed(Duration(milliseconds: 1200 - elapsed));
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    if (!mounted) return;

    if (errorMessage == null) {
      HapticFeedback.mediumImpact();
      showDialog(
        context: context,
        barrierColor: Colors.black.withOpacity(0.6),
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            decoration: BoxDecoration(
              color: kCardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.greenAccent.withOpacity(0.25)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded,
                      color: Colors.greenAccent, size: 34),
                ),
                const SizedBox(height: 20),
                const Text("Export Successful",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text("File saved successfully! Notes saved to $title.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 12, height: 1.5)),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kAccentColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: const Text("Awesome!",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context)),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(loc.lectureDetails,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15)),
              Text(
                widget.lecture.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.blueAccent, fontSize: 11),
              ),
            ],
          ),
          actions: [
            IconButton(
                onPressed: _showShareOptions,
                icon: const Icon(Icons.ios_share_rounded,
                    color: Colors.white, size: 20)),
          ],
          bottom: TabBar(
            indicatorColor: kAccentColor,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: loc.notesTab),
              Tab(text: loc.transcriptTab),
              Tab(text: loc.keywordsTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildNotesTab(loc),
            _buildTranscriptTab(loc),
            _buildKeywordsTab(loc),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) {
            setState(() => _currentIndex = i);
            if (i == 0) {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => StudyApp(
                        onLocaleChange: (Locale locale) {},
                      )));
            } else if (i == 2) {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          ProfileScreen(isDark: true, studentName: 'Laiba Sabir', averageScore: 90, onNameChanged:(String p1) {}, onScoreChanged: (int p1) {},)));
            }
          },
          backgroundColor: kCardColor,
          selectedItemColor: kAccentColor,
          unselectedItemColor: Colors.grey.withOpacity(0.5),
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
                icon: const Icon(Icons.home_rounded),
                label: loc.home),
            BottomNavigationBarItem(
                icon: const Icon(Icons.library_books_rounded),
                label: loc.library),
            BottomNavigationBarItem(
                icon: const Icon(Icons.person_rounded),
                label: loc.profile),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesTab(AppLocalizations loc) {
    final notesList = widget.lecture.notes;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildSectionHeader(loc.aiSummary),
        _buildInfoCard(widget.lecture.explanation.isNotEmpty ? widget.lecture.explanation : loc.lectureSummary),
        const SizedBox(height: 22),
        _buildSectionHeader(loc.keyPoints),
        if (notesList.isNotEmpty)
          ...List.generate(notesList.length, (index) => _buildKeyPoint(index + 1, notesList[index]))
        else ...[
          _buildKeyPoint(1, loc.kp1),
          _buildKeyPoint(2, loc.kp2),
          _buildKeyPoint(3, loc.kp3),
          _buildKeyPoint(4, loc.kp4),
        ]
      ],
    );
  }

  Widget _buildTranscriptTab(AppLocalizations loc) {
    final dynamic transcriptData = widget.lecture.transcript;

    if (transcriptData is List && transcriptData.isNotEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        itemCount: transcriptData.length,
        itemBuilder: (context, i) {
          final item = transcriptData[i];

          String speaker = loc.profName;
          String time = '0:00';
          String text = '';

          if (item is Map) {
            speaker = item['speaker']?.toString() ?? item['s']?.toString() ?? loc.profName;
            time = item['time']?.toString() ?? item['t']?.toString() ?? '0:00';
            text = item['text']?.toString() ?? item['txt']?.toString() ?? '';
          } else if (item is String) {
            text = item;
          }

          final bool isStudent = speaker.toLowerCase().contains('student') || speaker == loc.studName;

          return _buildChatBubble(
            speaker: speaker,
            time: time,
            text: text,
            isStudent: isStudent,
            loc: loc,
          );
        },
      );
    }
    else if (transcriptData is String && transcriptData.isNotEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionHeader("FULL TRANSCRIPT"),
          const SizedBox(height: 12),
          _buildInfoCard(transcriptData),
        ],
      );
    }
    else {
      final fallbackData = [
        {"s": loc.profName, "t": "0:00", "txt": loc.t1},
        {"s": loc.studName, "t": "0:45", "txt": loc.t3},
        {"s": loc.profName, "t": "1:20", "txt": loc.t2},
        {"s": loc.studName, "t": "1:35", "txt": "Could you please explain how this works in detail?"},
        {"s": loc.profName, "t": "2:10", "txt": "Sure, let me break it down step-by-step for you."},
      ];
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        itemCount: fallbackData.length,
        itemBuilder: (context, i) {
          final item = fallbackData[i];
          final String spk = item['s']?.toString() ?? loc.profName;
          final bool isStud = spk == loc.studName;
          return _buildChatBubble(
            speaker: spk,
            time: item['t']?.toString() ?? '0:00',
            text: item['txt']?.toString() ?? '',
            isStudent: isStud,
            loc: loc,
          );
        },
      );
    }
  }

  Widget _buildChatBubble({
    required String speaker,
    required String time,
    required String text,
    required bool isStudent,
    required AppLocalizations loc,
  }) {
    final Color avatarBg = isStudent
        ? Colors.blueAccent.withOpacity(0.18)
        : kAccentColor.withOpacity(0.18);
    final Color avatarText =
    isStudent ? Colors.blueAccent : kAccentColor;
    final Color bubbleBg = isStudent
        ? Colors.blueAccent.withOpacity(0.08)
        : kCardColor;
    final Color borderCol = isStudent
        ? Colors.blueAccent.withOpacity(0.22)
        : Colors.white.withOpacity(0.06);
    final String initials = isStudent ? "ST" : "PR";

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: avatarBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(initials,
                style: TextStyle(
                    color: avatarText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(speaker,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: avatarText,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius:
                          BorderRadius.circular(20)),
                      child: Text(time,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 10)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => HapticFeedback.selectionClick(),
                    onLongPress: () {
                      HapticFeedback.mediumImpact();
                      Clipboard.setData(
                          ClipboardData(text: text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Icons.copy_rounded,
                                  color: Colors.greenAccent,
                                  size: 16),
                              const SizedBox(width: 8),
                              Text(loc.copiedToClipboard),
                            ],
                          ),
                          backgroundColor: kSurfaceColor,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: bubbleBg,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(14),
                          bottomLeft: Radius.circular(14),
                          bottomRight: Radius.circular(14),
                        ),
                        border: Border.all(color: borderCol),
                      ),
                      child: Text(text,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              height: 1.55)),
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

  Widget _buildKeywordsTab(AppLocalizations loc) {
    final tags = widget.lecture.keywords.isNotEmpty
        ? widget.lecture.keywords
        : [loc.tag1, loc.tag2, loc.tag3, loc.tag4, loc.tag5];

    final definitions = widget.lecture.definitions;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(loc.topTopics),
          const SizedBox(height: 14),
          Wrap(
              spacing: 9,
              runSpacing: 9,
              children: tags
                  .map((tag) => _TappableChip(tag: tag))
                  .toList()),
          const SizedBox(height: 10),
          Divider(
              color: Colors.white.withOpacity(0.07), thickness: 1),
          const SizedBox(height: 20),
          _buildSectionHeader(loc.aiDefinitions),
          const SizedBox(height: 14),
          if (definitions.isNotEmpty)
            ...definitions.map((def) => _buildDefinitionCard(
              def['term'] ?? 'Term',
              def['definition'] ?? 'No definition provided',
            ))
          else ...[
            _buildDefinitionCard(loc.def1Title, loc.def1Desc),
            _buildDefinitionCard(loc.def2Title, loc.def2Desc),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) => Text(title,
      style: const TextStyle(
          color: Colors.grey,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.3));

  Widget _buildInfoCard(String text) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(15),
        border:
        Border.all(color: kAccentColor.withOpacity(0.2))),
    child: Text(text,
        style: const TextStyle(
            color: Colors.white70, height: 1.55)),
  );

  Widget _buildKeyPoint(int n, String t) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(12)),
    child: Row(children: [
      CircleAvatar(
          radius: 12,
          backgroundColor: kAccentColor.withOpacity(0.2),
          child: Text("$n",
              style: const TextStyle(
                  color: kAccentColor, fontSize: 12))),
      const SizedBox(width: 15),
      Expanded(
          child: Text(t,
              style: const TextStyle(
                  color: Colors.white, fontSize: 14))),
    ]),
  );

  Widget _buildDefinitionCard(String term, String definition) =>
      Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: kCardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: Colors.white.withOpacity(0.05))),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: kAccentColor,
                        shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(term,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ),
              ]),
              const SizedBox(height: 8),
              Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Text(definition,
                      style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                          height: 1.55))),
            ]),
      );
}

class _TappableChip extends StatelessWidget {
  final String tag;
  const _TappableChip({required this.tag});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => HapticFeedback.selectionClick(),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
            color: kSurfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: Colors.white.withOpacity(0.06))),
        child: Text(tag,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
      ),
    );
  }
}