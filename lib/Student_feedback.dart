import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';

class StudentFeedbackScreen extends StatefulWidget {
  const StudentFeedbackScreen({super.key});

  @override
  State<StudentFeedbackScreen> createState() => _StudentFeedbackScreenState();
}

class _StudentFeedbackScreenState extends State<StudentFeedbackScreen> {
  String selectedRating = "Excellent";
  final TextEditingController _feedbackController = TextEditingController();
  bool _isFirstLoad = true;

  // Emoji click hone par text update karne ka function
  void _updateFeedback(String label, String emoji, AppLocalizations? loc) {
    setState(() {
      selectedRating = label;

      // Dynamic fallback based on selected label
      String experienceText = "";
      if (label == "Poor") {
        experienceText = loc?.expPoor ?? "My experience was Poor! 😞";
      } else if (label == "Average") {
        experienceText = loc?.expAverage ?? "My experience was Average! 😐";
      } else if (label == "Good") {
        experienceText = loc?.expPoor ?? "My experience was Good! 😊";
      } else {
        experienceText = loc?.expExcellent ?? "My experience was Excellent! 🤩";
      }

      _feedbackController.text = experienceText;
    });
  }

  // Submit hone par message dikhane ka function
  void _submitFeedback(AppLocalizations? loc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.check_circle, color: Color(0xFF22D3EE), size: 60),
        content: Text(
          loc?.feedbackApproved ?? "Feedback Approved! ✅\nThank you for your response.",
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Color(0xFF6B21FF), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    // Initial load par localize base text apply karne ke liye
    if (_isFirstLoad && loc != null) {
      _feedbackController.text = loc.expExcellent!;
      _isFirstLoad = false;
    }

    const bgColor = Color(0xFF0F172A);
    const cardColor = Color(0xFF1E293B);
    const deepPurpleGlow = Color(0xFF6B21FF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          loc?.studentFeedbackTitle ?? "Student Feedback",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc?.experienceQuestion ?? "How was your experience?",
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                loc?.experienceSub ?? "Your feedback helps us to improve our learning environment.",
                style: TextStyle(color: Colors.white.withOpacity(0.54), fontSize: 14),
              ),
              const SizedBox(height: 35),

              // RATING CONTAINER
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Column(
                  children: [
                    Text(
                      loc?.rateOverall ?? "Rate your overall experience",
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 15),
                    ),
                    const SizedBox(height: 25),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildEmojiButton("😞", "Poor", loc?.ratingPoor ?? "Poor", loc),
                        _buildEmojiButton("😐", "Average", loc?.ratingAverage ?? "Average", loc),
                        _buildEmojiButton("😊", "Good", loc?.ratingPoor ?? "Good", loc),
                        _buildEmojiButton("🤩", "Excellent", loc?.ratingExcellent ?? "Excellent", loc),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // COMMENTS SECTION
              Text(
                loc?.additionalComments ?? "Additional Comments",
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _feedbackController,
                maxLines: 5,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: loc?.suggestionsHint ?? "Write your suggestions here...",
                  hintStyle: const TextStyle(color: Colors.white24),
                  filled: true,
                  fillColor: cardColor,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: deepPurpleGlow),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // SUBMIT BUTTON
              GestureDetector(
                onTap: () => _submitFeedback(loc),
                child: Container(
                  width: double.infinity,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(color: deepPurpleGlow.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8)),
                    ],
                    gradient: const LinearGradient(colors: [deepPurpleGlow, Color(0xFF8B5CF6)]),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    loc?.submitFeedbackBtn ?? "Submit Feedback",
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmojiButton(String emoji, String internalLabel, String displayLabel, AppLocalizations? loc) {
    bool isHighlighted = selectedRating == internalLabel;
    return GestureDetector(
      onTap: () => _updateFeedback(internalLabel, emoji, loc),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isHighlighted ? const Color(0xFF6B21FF).withOpacity(0.15) : Colors.transparent,
              border: isHighlighted ? Border.all(color: const Color(0xFF22D3EE), width: 2) : null,
              boxShadow: isHighlighted ? [BoxShadow(color: const Color(0xFF22D3EE).withOpacity(0.3), blurRadius: 15)] : null,
            ),
            child: Text(
              emoji,
              style: TextStyle(fontSize: isHighlighted ? 42 : 32),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            displayLabel,
            style: TextStyle(
              color: isHighlighted ? Colors.white : Colors.white38,
              fontSize: 12,
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}