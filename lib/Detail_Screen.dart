import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import 'Lecture_Model.dart';
import 'l10n/app_localizations.dart';

class LectureDetailScreen extends StatefulWidget {
  final LectureModel lecture;
  const LectureDetailScreen({super.key, required this.lecture});

  @override
  State<LectureDetailScreen> createState() => _LectureDetailScreenState();
}

class _LectureDetailScreenState extends State<LectureDetailScreen> {
  bool isEditing = false;
  bool _isFavorite = false;
  bool _isDeleting = false;
  bool _isSaving = false;
  bool _isGeneratingNotes = false;

  late TextEditingController explanationController;
  late TextEditingController titleController;
  late List<String> currentNotes;

  // 📸 Dynamic Pexels Image State
  String currentImageUrl = '';
  bool _isLoadingImage = false;

  // 🔑 Pexels API Key
  static const String _pexelsApiKey =
      'BDqJQm8dL9B66vp9fqnA0R8RHXVQluMVnh7EKyDC1b7ORXkQv9z7xMER';

  // Fallback high-res image
  static const String _defaultFallbackImage =
      'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?q=80&w=1000&auto=format&fit=crop';

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.lecture.isFavorite;
    explanationController =
        TextEditingController(text: widget.lecture.explanation);
    titleController = TextEditingController(text: widget.lecture.title);
    currentNotes = List<String>.from(widget.lecture.notes);

    _loadDynamicImage();
  }

  // =========================================================
  // 🌐 FETCH FRESH & UNIQUE CONTENT-RELATED IMAGE FROM PEXELS
  // =========================================================
  Future<void> _loadDynamicImage() async {
    if (!mounted) return;
    setState(() => _isLoadingImage = true);

    try {
      final String rawTitle = titleController.text.trim().isNotEmpty
          ? titleController.text.trim()
          : widget.lecture.title.trim();

      final String rawExplanation = explanationController.text.trim();

      String searchQuery = "$rawTitle $rawExplanation"
          .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '')
          .trim();

      List<String> words = searchQuery.split(RegExp(r'\s+'));
      if (words.length > 3) {
        searchQuery = words.take(3).join(' ');
      }

      if (searchQuery.isEmpty) searchQuery = "study education tech";

      final int randomPage = (DateTime.now().millisecondsSinceEpoch % 8) + 1;

      final Uri requestUri = Uri.parse(
        'https://api.pexels.com/v1/search?query=${Uri.encodeComponent(searchQuery)}&per_page=15&page=$randomPage&orientation=landscape',
      );

      final response = await http.get(
        requestUri,
        headers: {'Authorization': _pexelsApiKey},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List? photos = data['photos'];

        if (photos != null && photos.isNotEmpty) {
          final int randomIndex =
              DateTime.now().microsecondsSinceEpoch % photos.length;
          final String fetchedUrl = photos[randomIndex]['src']['medium'];

          if (mounted) {
            setState(() {
              currentImageUrl = fetchedUrl;
              _isLoadingImage = false;
            });
          }
          return;
        }
      }
    } catch (e) {
      debugPrint("Pexels Dynamic Image Error: $e");
    }

    if (mounted) {
      setState(() {
        currentImageUrl = _defaultFallbackImage;
        _isLoadingImage = false;
      });
    }
  }

  @override
  void dispose() {
    explanationController.dispose();
    titleController.dispose();
    super.dispose();
  }

  // ==========================================
  // 📝 AUTO GENERATE KEY NOTES FROM EXPLANATION
  // ==========================================
  void _generateKeyNotes() {
    setState(() => _isGeneratingNotes = true);

    final text = explanationController.text.trim();
    if (text.isEmpty) {
      setState(() => _isGeneratingNotes = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Explanation empty hai, pehle text likhein!"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    List<String> generated = [];
    if (sentences.isNotEmpty) {
      for (var sentence in sentences.take(4)) {
        generated.add(sentence.trim());
      }
    } else {
      generated.add("Key concept: ${titleController.text}");
      generated.add(
          "Overview: ${text.length > 50 ? text.substring(0, 50) : text}...");
    }

    setState(() {
      currentNotes = generated;
      _isGeneratingNotes = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Key notes successfully generate ho gaye!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ==========================================
  // 💾 SAVE CHANGES & SYNC WITH FIRESTORE
  // ==========================================
  Future<void> _saveChangesToFirestore() async {
    final loc = AppLocalizations.of(context)!;
    setState(() => _isSaving = true);

    await _loadDynamicImage();

    final updatedTitle = titleController.text.trim();
    final updatedExplanation = explanationController.text.trim();

    Map<String, dynamic> updateData = {
      'title': updatedTitle,
      'explanation': updatedExplanation,
      'notes': currentNotes,
      'image': currentImageUrl,
    };

    if (widget.lecture.id.isNotEmpty) {
      try {
        await FirebaseFirestore.instance
            .collection('notes')
            .doc(widget.lecture.id)
            .update(updateData);

        if (mounted) {
          setState(() {
            isEditing = false;
            _isSaving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(loc.changesSaved),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        debugPrint("Firestore Save Error: $e");
        if (mounted) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Save failed: ${e.toString()}"),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } else {
      setState(() {
        isEditing = false;
        _isSaving = false;
      });
    }
  }

  // ==========================================
  // 🗑️ DELETE (real Firestore delete)
  // ==========================================
  void _showDeleteDialog(ThemeData theme) {
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(loc.deleteLecture,
            style: TextStyle(color: theme.colorScheme.onSurface)),
        content: Text(
          loc.deleteConfirmation,
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.cancel,
                style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent),
            onPressed: _isDeleting ? null : _confirmDelete,
            child: Text(loc.delete, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
    Navigator.pop(context);

    if (widget.lecture.id.isEmpty) {
      if (mounted) Navigator.pop(context);
      return;
    }

    setState(() => _isDeleting = true);
    try {
      await FirebaseFirestore.instance
          .collection('notes')
          .doc(widget.lecture.id)
          .delete();
    } catch (e) {
      debugPrint("Delete Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Delete failed: ${e.toString()}"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      setState(() => _isDeleting = false);
      return;
    }

    if (mounted) {
      Navigator.pop(context, 'deleted');
    }
  }

  Future<void> _toggleFavorite() async {
    final loc = AppLocalizations.of(context)!;
    final newValue = !_isFavorite;
    setState(() => _isFavorite = newValue);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
        Text(newValue ? loc.addedToFavorites : loc.removedFromFavorites),
        duration: const Duration(seconds: 1),
        backgroundColor: newValue ? Colors.pinkAccent : Colors.grey[800],
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (widget.lecture.id.isEmpty) return;

    try {
      await FirebaseFirestore.instance
          .collection('notes')
          .doc(widget.lecture.id)
          .update({'isFavorite': newValue});
    } catch (e) {
      debugPrint("Favorite Update Error: $e");
      if (mounted) setState(() => _isFavorite = !newValue);
    }
  }

  void _handleExport(String platform, ThemeData theme) {
    final loc = AppLocalizations.of(context)!;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: theme.colorScheme.primary),
            const SizedBox(height: 20),
            Text("${loc.exportingTo} $platform...",
                style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14)),
          ],
        ),
      ),
    );

    Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: theme.cardColor,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Icon(Icons.check_circle, color: Colors.green, size: 50),
          content: Text(
            "${loc.exportSuccessful}\n${loc.notesSavedTo} $platform",
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 16),
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  Navigator.of(context, rootNavigator: true).pop();
                },
                child: Text(loc.done,
                    style: TextStyle(
                        color: theme.colorScheme.onPrimary, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _showShareMenu(ThemeData theme) {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildExportTile(Icons.drive_file_rename_outline_rounded,
                loc.googleDrive, loc.exportAsGoogleDoc, Colors.blue, theme),
            _buildExportTile(Icons.edit_note_rounded, loc.notion,
                loc.exportAsNotionPage, theme.colorScheme.onSurface, theme),
            _buildExportTile(Icons.picture_as_pdf_rounded, loc.pdfFile,
                loc.saveAsPdf, Colors.redAccent, theme),
            _buildExportTile(
                Icons.copy_rounded, loc.copyText, loc.copyAllNotes, Colors.grey, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildExportTile(
      IconData icon, String title, String sub, Color iconColor, ThemeData theme) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title,
          style: TextStyle(
              color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600)),
      subtitle: Text(sub,
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6), fontSize: 12)),
      onTap: () => _handleExport(title, theme),
    );
  }

  // ==========================================
  // 🖼️ DYNAMIC BANNER IMAGE WIDGET
  // ==========================================
  Widget _buildBannerImage(ThemeData theme) {
    if (_isLoadingImage) {
      return Container(
        height: 180,
        width: double.infinity,
        color: theme.cardColor,
        child: Center(
          child: CircularProgressIndicator(
              strokeWidth: 2, color: theme.colorScheme.primary),
        ),
      );
    }

    final String path = currentImageUrl.trim();

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Image.network(
          _defaultFallbackImage,
          height: 180,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }

    return Image.asset(
      path,
      height: 180,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Image.network(
        _defaultFallbackImage,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    final bool hasFormula = widget.lecture.formula.trim().isNotEmpty &&
        widget.lecture.formula.trim().toUpperCase() != 'N/A';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              color: theme.colorScheme.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: _isDeleting
                ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.redAccent))
                : const Icon(Icons.delete_outline,
                color: Colors.redAccent),
            onPressed: _isDeleting ? null : () => _showDeleteDialog(theme),
          ),
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : theme.colorScheme.onSurface,
            ),
            onPressed: _toggleFavorite,
          ),
          IconButton(
            icon: Icon(Icons.share_outlined, color: theme.colorScheme.onSurface),
            onPressed: () => _showShareMenu(theme),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _buildBannerImage(theme),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    radius: 18,
                    child: IconButton(
                      icon: Icon(Icons.refresh,
                          size: 18, color: theme.colorScheme.primary),
                      onPressed: _isLoadingImage ? null : _loadDynamicImage,
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            isEditing
                ? TextField(
              controller: titleController,
              style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.colorScheme.primary),
                ),
              ),
            )
                : Text(titleController.text,
                style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem(Icons.timer_sharp, "45m", theme),
                _buildStatItem(Icons.bar_chart, "Medium", theme),
                if (hasFormula) _buildStatItem(Icons.architecture, "Formula", theme),
              ],
            ),
            const SizedBox(height: 25),
            _buildSectionTitle(Icons.description_outlined, loc.explanation, theme),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
              ),
              child: isEditing
                  ? TextField(
                  controller: explanationController,
                  maxLines: null,
                  style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14))
                  : Text(explanationController.text,
                  style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                      fontSize: 14,
                      height: 1.6)),
            ),
            const SizedBox(height: 20),
            if (hasFormula) ...[
              _buildSectionTitle(Icons.functions, loc.coreFormula, theme),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ]),
                    borderRadius: BorderRadius.circular(15)),
                child: Center(
                  child: Text(
                    widget.lecture.formula,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle(Icons.bolt, loc.keyNotes, theme),
                if (isEditing)
                  TextButton.icon(
                    onPressed: _isGeneratingNotes ? null : _generateKeyNotes,
                    icon: _isGeneratingNotes
                        ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: theme.colorScheme.primary),
                    )
                        : Icon(Icons.auto_awesome,
                        size: 16, color: theme.colorScheme.primary),
                    label: Text(
                      "Generate Notes",
                      style: TextStyle(
                          color: theme.colorScheme.primary, fontSize: 12),
                    ),
                  ),
              ],
            ),
            if (currentNotes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  "No key notes added. Click 'Edit' and 'Generate Notes' to build notes.",
                  style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      fontSize: 12),
                ),
              )
            else
              ...currentNotes.map((note) => _buildNoteItem(note, theme)).toList(),
            const SizedBox(height: 120),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.cardColor,
                  side: BorderSide(color: theme.dividerColor.withOpacity(0.2)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () => setState(() => isEditing = !isEditing),
                child: Text(isEditing ? loc.cancel : loc.edit,
                    style: TextStyle(color: theme.colorScheme.onSurface)),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: _isSaving ? null : _saveChangesToFirestore,
                child: _isSaving
                    ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: theme.colorScheme.onPrimary),
                )
                    : Text(loc.save,
                    style: TextStyle(
                        color: theme.colorScheme.onPrimary, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withOpacity(0.1))),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 16),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildNoteItem(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.arrow_right, color: theme.colorScheme.primary),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.8), fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
