
import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'package:http/http.dart' as http;
import 'dart:async';

import 'Preview_Screen.dart';
import 'l10n/app_localizations.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();

  // ⚠️ Cloudinary Configuration Keys
  final String _cloudName = "xebbpq2v";
  final String _uploadPreset = "Study_flow vision";

  // ☁️ CLOUDINARY UPLOAD METHOD
  Future<String?> _uploadToCloudinary(dynamic imageSource) async {
    try {
      final uri = Uri.parse("https://api.cloudinary.com/v1_1/$_cloudName/image/upload");
      var request = http.MultipartRequest('POST', uri);

      request.fields['upload_preset'] = _uploadPreset;

      if (imageSource is String) {
        request.files.add(await http.MultipartFile.fromPath('file', imageSource));
      } else if (imageSource is Uint8List) {
        request.files.add(http.MultipartFile.fromBytes('file', imageSource, filename: 'upload.jpg'));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        return responseData['secure_url'];
      } else {
        print("Cloudinary Error: ${response.body}");
      }
    } catch (e) {
      print("Upload Exception: $e");
    }
    return null;
  }

  void _goToPreview(dynamic imageSource, String? cloudinaryUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PreviewScreen(
          imageSource: imageSource,
          cloudinaryUrl: cloudinaryUrl,
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? photo = await _picker.pickImage(source: source);
    if (photo != null && mounted) {

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Color(0xFF00D2FF)),
        ),
      );

      dynamic localImage;
      if (kIsWeb) {
        localImage = await photo.readAsBytes();
      } else {
        localImage = photo.path;
      }

      String? uploadedUrl = await _uploadToCloudinary(localImage);

      if (mounted) Navigator.pop(context);

      if (uploadedUrl != null) {
        if (mounted) _goToPreview(localImage, uploadedUrl);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Cloudinary image upload failed! Please try again."),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    // 💡 Detect Theme Mode dynamically
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // 🎨 Dynamic Colors Palette for Light & Dark Modes
    final backgroundColor = isDark ? const Color(0xFF0F111A) : const Color(0xFFF5F5F7); // Off-white in light mode
    final containerColor = isDark ? const Color(0xFF1A1F2E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subtitleColor = isDark ? Colors.white.withOpacity(0.5) : const Color(0xFF64748B);
    final borderColor = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.06);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          loc.ocrSnapToNotes,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20),
        child: Column(
          children: [
            // Main Action Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: BoxDecoration(
                color: containerColor,
                borderRadius: BorderRadius.circular(35),
                border: Border.all(color: borderColor),
                boxShadow: isDark
                    ? []
                    : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00D2FF).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.camera_outlined,
                      color: Color(0xFF00D2FF),
                      size: 45,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    loc.snapYourNotes,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    loc.pointYourCamera,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: subtitleColor,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  GestureDetector(
                    onTap: () => _pickImage(ImageSource.camera),
                    child: Container(
                      height: 85,
                      width: 85,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00D2FF), Color(0xFF6C63FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00D2FF).withOpacity(0.35),
                            blurRadius: 15,
                          )
                        ],
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 35),
                    ),
                  ),
                  const SizedBox(height: 35),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.image_outlined, color: Color(0xFF6C63FF)),
                      label: Text(
                        loc.chooseFromGallery,
                        style: const TextStyle(color: Color(0xFF6C63FF)),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(color: Color(0xFF6C63FF)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Tips Container
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? containerColor.withOpacity(0.5) : containerColor,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: borderColor),
                boxShadow: isDark
                    ? []
                    : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.forBestResults,
                    style: const TextStyle(
                      color: Color(0xFF00D2FF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildTip(Icons.light_mode_outlined, loc.ensureGoodLighting, subtitleColor),
                  _buildTip(Icons.phonelink_ring_outlined, loc.holdPhoneSteady, subtitleColor),
                  _buildTip(Icons.edit_note_outlined, loc.supportsPrintedText, subtitleColor),
                  _buildTip(Icons.language_outlined, loc.worksWithLanguages, subtitleColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(IconData icon, String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00D2FF), size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}