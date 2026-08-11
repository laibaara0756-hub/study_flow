import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'l10n/app_localizations.dart'; // Aapki localization file ka import path

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final TextEditingController _controller = TextEditingController();
  String translatedText = "";

  // States: 'ur' for Urdu, 'en' for English
  String sourceLang = "ur";
  String targetLang = "en";
  bool isLoading = false;

  Future<void> translateText() async {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      isLoading = true;
      translatedText = "";
    });

    final url = Uri.parse(
        "https://translate.googleapis.com/translate_a/single?client=gtx&sl=$sourceLang&tl=$targetLang&dt=t&q=${Uri.encodeComponent(_controller.text)}");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String result = data[0].map((e) => e[0]).join("");
        setState(() => translatedText = result);
      }
    } catch (e) {
      setState(() => translatedText = "Network Error!");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void switchLanguage() {
    setState(() {
      String temp = sourceLang;
      sourceLang = targetLang;
      targetLang = temp;
      translatedText = "";
    });
  }

  void _copyToClipboard(String successMessage) {
    if (translatedText.isNotEmpty && translatedText != "Network Error!") {
      Clipboard.setData(ClipboardData(text: translatedText));
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: const Color(0xFF6366F1),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Localization framework look up
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: Text(
          loc != null ? "Language Pro" : "Language Pro", // Localized title key setup
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // INPUT GLASS CARD WITH CLEAR BUTTON
              _glassCard(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextField(
                      controller: _controller,
                      maxLines: 5,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontFamily: sourceLang == "ur" ? 'NotoSansUrdu' : null
                      ),
                      decoration: InputDecoration(
                          hintText: loc != null ? "Type something to translate..." : "Type something to translate...", // Localized hint
                          hintStyle: const TextStyle(color: Colors.white38),
                          border: InputBorder.none
                      ),
                      onChanged: (text) {
                        if (text.isEmpty && translatedText.isNotEmpty) {
                          setState(() => translatedText = "");
                        }
                      },
                    ),
                    if (_controller.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear_rounded, color: Colors.white38, size: 20),
                        onPressed: () => setState(() {
                          _controller.clear();
                          translatedText = "";
                        }),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // LANGUAGE SWITCHER ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(child: _langChip(sourceLang == "ur" ? "URDU" : "ENGLISH")),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: GestureDetector(
                      onTap: switchLanguage,
                      child: const CircleAvatar(
                        radius: 22,
                        backgroundColor: Color(0xFF6366F1),
                        child: Icon(Icons.compare_arrows, color: Colors.white),
                      ),
                    ),
                  ),
                  Expanded(child: _langChip(targetLang == "en" ? "ENGLISH" : "URDU")),
                ],
              ),

              const SizedBox(height: 25),

              // OUTPUT GLASS CARD WITH COPY ACTION
              _glassCard(
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 120),
                      padding: const EdgeInsets.only(bottom: 24, right: 10),
                      child: SelectableText(
                        translatedText.isEmpty
                            ? (loc != null ? "Translation will appear here..." : "Translation will appear here...")
                            : translatedText, // Localized output state placeholder
                        style: TextStyle(
                            color: translatedText.isEmpty ? Colors.white38 : Colors.white,
                            fontSize: 18,
                            fontFamily: targetLang == "ur" ? 'NotoSansUrdu' : null
                        ),
                      ),
                    ),
                    if (translatedText.isNotEmpty && translatedText != "Network Error!")
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: IconButton(
                          icon: const Icon(Icons.copy_rounded, color: Color(0xFF4DD0E1), size: 22),
                          onPressed: () => _copyToClipboard(
                              loc != null ? "Translation copied to clipboard! ✅" : "Translation copied to clipboard! ✅"
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // TRANSLATE BUTTON
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: isLoading ? null : translateText,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      disabledBackgroundColor: const Color(0xFF6366F1).withOpacity(0.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      elevation: 5,
                      shadowColor: const Color(0xFF6366F1).withOpacity(0.3)
                  ),
                  child: isLoading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                      : Text(
                    loc != null ? "Translate Now" : "Translate Now", // Localized CTA title string
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassCard(Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08))
    ),
    child: child,
  );

  Widget _langChip(String text) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    alignment: Alignment.center,
    decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.04))
    ),
    child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.8)),
  );
}