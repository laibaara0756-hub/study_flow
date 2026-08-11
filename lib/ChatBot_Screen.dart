import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();


  final apiKey = dotenv.env['CHATBOT'];

  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    _controller.clear();

    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
        headers: {
          "Authorization": "Bearer $apiKey",
          "Content-Type": "application/json",
          "HTTP-Referer": "http://localhost",
          "X-Title": "Flutter Chatbot"
        },
        body: jsonEncode({
          "model": "openai/gpt-4o-mini",
          "max_tokens": 300,
          "messages": [
            {
              "role": "system",
              "content": "You are a concise StudyFlow assistant. Give short, highly structured responses in clean styling."
            },
            ..._messages
          ]
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final reply = data['choices'][0]['message']['content'];
        setState(() {
          _messages.add({'role': 'assistant', 'content': reply});
        });
      } else {
        setState(() {
          _messages.add({
            'role': 'assistant',
            'content': "Error getting response. Please try again."
          });
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': "Network error: Connection timed out."
        });
      });
    }

    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  // ================= UPGRADED UI COMPONENTS =================

  Widget _buildMessage(Map<String, String> msg) {
    final isUser = msg['role'] == 'user';
    // Colors tuned directly with the application pastel glass tones palette
    final Color bubbleThemeColor = isUser ? const Color(0xFF90CAF9) : const Color(0xFFFFB7CE);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: bubbleThemeColor.withOpacity(isUser ? 0.12 : 0.05), // Realistic soft tint transparency
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 20),
          ),
          border: Border.all(
              color: bubbleThemeColor.withOpacity(isUser ? 0.35 : 0.15),
              width: 1.5
          ),
          boxShadow: [
            BoxShadow(
              color: bubbleThemeColor.withOpacity(0.02),
              blurRadius: 10,
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Column(
                crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(
                    isUser ? "You" : "Study Flow AI",
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: bubbleThemeColor.withOpacity(0.7),
                        letterSpacing: 0.5
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    msg['content'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Soft modern pulse dot replacement for raw standard indicators
  Widget _typingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFB7CE).withOpacity(0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFB7CE).withOpacity(0.1), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFFFB7CE),
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _inputBar() {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24, top: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, const Color(0xFF0F111A).withOpacity(0.9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: "Type your query here...",
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      border: InputBorder.none,
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Clean Glass Gradient Capsule Submit Trigger
          GestureDetector(
            onTap: () => _sendMessage(_controller.text),
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF90CAF9), Color(0xFFFFB7CE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFB7CE).withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Color(0xFF0F111A), size: 20),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF0F111A); // Synced backdrop canvas

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0C14), Color(0xFF141226)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),

              // CUSTOM APP BAR REGION
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Study Flow AI",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.6),
                    ),
                    IconButton(
                      // 🔴 FIXED: Icons.auto_awesome use kiya hai jo bilkul sahi chalega
                      icon: const Icon(Icons.auto_awesome, color: Color(0xFFFFB7CE), size: 22),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              const Divider(color: Colors.white10, height: 20, thickness: 1),

              // CHAT BODY CONTEXT LAYER
              Expanded(
                child: _messages.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF90CAF9).withOpacity(0.05),
                          border: Border.all(color: const Color(0xFF90CAF9).withOpacity(0.15)),
                        ),
                        child: const Icon(Icons.psychology_rounded, color: Color(0xFF90CAF9), size: 40),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Your Personal Study Copilot",
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Ask me anything about your schedule or concept gaps.",
                        style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _messages.length + (_isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length) {
                      return _typingIndicator();
                    }
                    return _buildMessage(_messages[index]);
                  },
                ),
              ),
              _inputBar(),
            ],
          ),
        ),
      ),
    );
  }
}