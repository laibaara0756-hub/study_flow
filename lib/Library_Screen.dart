import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Lecture_Model.dart';
import 'package:study_flowproject/Home_Screen.dart';
import 'package:study_flowproject/Profile_Screen.dart';
import 'l10n/app_localizations.dart';

class LectureDetailedScreen extends StatefulWidget {
  final LectureModel? lecture;
  final String? audioPath;
  final String? audioName;

  const LectureDetailedScreen({
    super.key,
    this.lecture,
    this.audioPath,
    this.audioName,
    required String userId, required LectureModel lectureModel,
  });

  @override
  State<LectureDetailedScreen> createState() => _LectureDetailScreenState();
}

class _LectureDetailScreenState extends State<LectureDetailedScreen> {
  int _currentIndex = 1;
  LectureModel? _activeLecture;

  @override
  void initState() {
    super.initState();
    if (widget.lecture != null) {
      _activeLecture = widget.lecture!;
    }
  }

  void _showShareOptions() {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loc.exportNotes,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildExportTile(
                Icons.drive_file_rename_outline_rounded,
                loc.googleDrive,
                loc.exportAsGoogleDoc,
                Colors.blue,
                theme,
              ),
              _buildExportTile(
                Icons.edit_note_rounded,
                loc.notion,
                loc.exportAsNotionPage,
                theme.colorScheme.onSurface,
                theme,
              ),
              _buildExportTile(
                Icons.picture_as_pdf_rounded,
                loc.pdfFile,
                loc.saveAsPdf,
                Colors.redAccent,
                theme,
              ),
              _buildExportTile(
                Icons.copy_rounded,
                loc.copyText,
                loc.copyAllNotes,
                theme.colorScheme.onSurface.withOpacity(0.6),
                theme,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExportTile(
      IconData icon,
      String title,
      String sub,
      Color iconColor,
      ThemeData theme,
      ) {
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
      title: Text(
        title,
        style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14),
      ),
      subtitle: Text(
        sub,
        style: TextStyle(
          color: theme.colorScheme.onSurface.withOpacity(0.5),
          fontSize: 12,
        ),
      ),
      onTap: () => Navigator.pop(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final String currentTitle =
        _activeLecture?.title ?? widget.audioName ?? "Live Session";

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: theme.colorScheme.onSurface,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            children: [
              Text(
                loc.lectureDetails,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 15,
                ),
              ),
              Text(
                currentTitle,
                style: TextStyle(color: primaryColor, fontSize: 11),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _showShareOptions,
              icon: Icon(
                Icons.ios_share_rounded,
                color: theme.colorScheme.onSurface,
                size: 20,
              ),
            ),
          ],
          bottom: TabBar(
            indicatorColor: primaryColor,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: theme.colorScheme.onSurface,
            unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.5),
            labelStyle:
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: loc.notesTab),
              Tab(text: loc.transcriptTab),
              Tab(text: loc.keywordsTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildNotesTab(loc, theme),
            _buildTranscriptTab(loc, theme),
            _buildKeywordsTab(loc, theme),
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
                  builder: (_) => StudyApp(onLocaleChange: (Locale locale) {}),
                ),
              );
            } else if (i == 2) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(
                    isDark: theme.brightness == Brightness.dark,
                    studentName: 'Laiba Sabir',
                    averageScore: 85,
                    onNameChanged: (newName) {},
                    onScoreChanged: (newScore) {},
                  ),
                ),
              );
            }
          },
          backgroundColor: theme.cardColor,
          selectedItemColor: primaryColor,
          unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.5),
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
                icon: const Icon(Icons.home_rounded), label: loc.home),
            BottomNavigationBarItem(
                icon: const Icon(Icons.library_books_rounded),
                label: loc.library),
            BottomNavigationBarItem(
                icon: const Icon(Icons.person_rounded), label: loc.profile),
          ],
        ),
      ),
    );
  }

  // 📝 Notes Tab: Displays live response strings cleanly
  Widget _buildNotesTab(AppLocalizations loc, ThemeData theme) {
    final notesList = _activeLecture?.notes ?? [];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildSectionHeader(loc.keyPoints, theme),
        const SizedBox(height: 4),
        if (notesList.isEmpty)
          _buildEmptyPlaceholder("Processing real-time lecture summary...", theme)
        else
          ...notesList.asMap().entries.map((entry) {
            return _buildKeyPoint(entry.key + 1, entry.value, theme);
          }),
      ],
    );
  }

  // 🗣️ Transcript Tab: Pure streaming data layout
  // FIXED: now safely handles both List<Map> transcript segments AND
  // plain String transcripts (as saved by MediaBackendService), instead
  // of assuming it's always a List and indexing/keying into it blindly.
  Widget _buildTranscriptTab(AppLocalizations loc, ThemeData theme) {
    final dynamic rawTranscript = _activeLecture?.transcript;

    // Case 1: transcript is a List of segments (Map or String entries)
    if (rawTranscript is List && rawTranscript.isNotEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        itemCount: rawTranscript.length,
        itemBuilder: (context, i) {
          final item = rawTranscript[i];

          String speakerName = 'Unknown';
          String timestamp = '0:00';
          String textContent = '';

          if (item is Map) {
            speakerName = item['speaker']?.toString() ?? 'Unknown';
            timestamp = item['time']?.toString() ?? '0:00';
            textContent = item['text']?.toString() ?? '';
          } else if (item is String) {
            textContent = item;
          }

          final bool isStudent = speakerName == 'Laiba Sabir' ||
              speakerName.toLowerCase().contains('student');

          return _buildChatBubble(
            speaker: speakerName,
            time: timestamp,
            text: textContent,
            isStudent: isStudent,
            theme: theme,
          );
        },
      );
    }

    // Case 2: transcript is a plain String (as saved by MediaBackendService)
    if (rawTranscript is String && rawTranscript.isNotEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionHeader("FULL TRANSCRIPT", theme),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
            ),
            child: Text(
              rawTranscript,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      );
    }

    // Case 3: nothing available yet
    return Center(
      child: _buildEmptyPlaceholder("No transcript tokens processed yet.", theme),
    );
  }

  // 🏷️ Keywords & Definitions Tab
  Widget _buildKeywordsTab(AppLocalizations loc, ThemeData theme) {
    final keywordsList = _activeLecture?.keywords ?? [];
    final definitionsList = _activeLecture?.definitions ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(loc.topTopics, theme),
          const SizedBox(height: 16),
          if (keywordsList.isEmpty)
            _buildEmptyPlaceholder("Generating analytical tokens...", theme)
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: keywordsList
                  .map((tag) => _TappableChip(tag: tag, theme: theme))
                  .toList(),
            ),
          const SizedBox(height: 24),
          Divider(color: theme.dividerColor.withOpacity(0.1), thickness: 1),
          const SizedBox(height: 24),
          _buildSectionHeader(loc.aiDefinitions, theme),
          const SizedBox(height: 16),
          if (definitionsList.isEmpty)
            _buildEmptyPlaceholder("Waiting for context definitions mapping...", theme)
          else
            ...definitionsList.map((def) {
              final term = def['term'] ?? '';
              final definition = def['definition'] ?? '';
              return _buildDefinitionCard(term, definition, theme);
            }),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) => Text(
    title,
    style: TextStyle(
      color: theme.colorScheme.onSurface.withOpacity(0.5),
      fontSize: 11,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.3,
    ),
  );

  Widget _buildEmptyPlaceholder(String message, ThemeData theme) => Center(
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 40),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: theme.colorScheme.onSurface.withOpacity(0.4),
          fontSize: 12,
          fontStyle: FontStyle.italic,
        ),
        textAlign: TextAlign.center,
      ),
    ),
  );

  Widget _buildKeyPoint(int n, String t, ThemeData theme) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
          child: Text(
            "$n",
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            t,
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildChatBubble({
    required String speaker,
    required String time,
    required String text,
    required bool isStudent,
    required ThemeData theme,
  }) {
    final primaryColor = theme.colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment:
        isStudent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
            isStudent ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              Text(
                speaker,
                style: TextStyle(
                  color: isStudent ? primaryColor : Colors.blueAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                time,
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.4),
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isStudent
                  ? primaryColor.withOpacity(0.12)
                  : theme.cardColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(14),
                topRight: const Radius.circular(14),
                bottomLeft: Radius.circular(isStudent ? 14 : 0),
                bottomRight: Radius.circular(isStudent ? 0 : 14),
              ),
              border: Border.all(
                color: isStudent
                    ? primaryColor.withOpacity(0.25)
                    : theme.dividerColor.withOpacity(0.08),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefinitionCard(String term, String definition, ThemeData theme) =>
      Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  term,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Text(
                definition,
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.65),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
}

class _TappableChip extends StatelessWidget {
  final String tag;
  final ThemeData theme;

  const _TappableChip({required this.tag, required this.theme});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => HapticFeedback.selectionClick(),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.dividerColor.withOpacity(0.12)),
        ),
        child: Text(
          tag,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}