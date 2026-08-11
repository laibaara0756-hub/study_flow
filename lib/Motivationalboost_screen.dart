import 'dart:ui';
import 'package:flutter/material.dart';

class MotivationBoostScreen extends StatefulWidget {
  const MotivationBoostScreen({Key? key}) : super(key: key);

  @override
  State<MotivationBoostScreen> createState() => _MotivationBoostScreenState();
}

class _MotivationBoostScreenState extends State<MotivationBoostScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  // 🎨 Color shades and large quotes
  final List<Map<String, dynamic>> _motivationQuotes = [
    {
      "quote": "Your well-being\nis the engine of\nyour success.\nTake care of it.",
      "author": "Anonymous",
      "color": const Color(0xFFE91E63), // Pink
      "lightBg": const Color(0xFFFBBED3),
    },
    {
      "quote": "Quiet your thoughts.\nTake a mindful minute\nto align your focus\nand energy.",
      "author": "StudyFlow",
      "color": const Color(0xFF2E7D32), // Green
      "lightBg": const Color(0xFFC7EBD4),
    },
    {
      "quote": "Count your blessings.\nGratitude turns what\nwe have into\nenough.",
      "author": "Jim Rohn",
      "color": const Color(0xFFF57F17), // Yellow/Amber
      "lightBg": const Color(0xFFFDE5A9),
    },
    {
      "quote": "Exhale the pressure.\nOne quick de-stress\ncan shift your entire\nday.",
      "author": "Anonymous",
      "color": const Color(0xFF0288D1), // Blue
      "lightBg": const Color(0xFFBFE5F9),
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.82, initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 15),

            // TOP BAR NAVIGATION
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: theme.colorScheme.onSurface,
                      size: 22,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 22),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // SCREEN TITLE HEADER
            Text(
              'MOTIVATIONAL BOOST',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Your personalized focus for today',
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
                fontWeight: FontWeight.w400,
              ),
            ),

            const SizedBox(height: 40),

            // HORIZONTAL GLASS CARD SLIDER (CAROUSEL)
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _motivationQuotes.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  double scale = _currentPage == index ? 1.0 : 0.92;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    transform: Matrix4.identity()..scale(scale),
                    transformAlignment: Alignment.center,
                    child: _buildFrostedQuoteCard(_motivationQuotes[index], isDark, theme),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            // DOT SLIDER INDICATORS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _motivationQuotes.length,
                    (index) {
                  final activeColor = isDark
                      ? _motivationQuotes[index]['lightBg']
                      : _motivationQuotes[index]['color'];

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    height: 7,
                    width: _currentPage == index ? 22 : 7,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? activeColor
                          : theme.colorScheme.onSurface.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  // PURE FROSTED GLASS CARDS WITH ADAPTIVE THEME CONTRAST
  Widget _buildFrostedQuoteCard(Map<String, dynamic> item, bool isDark, ThemeData theme) {
    final Color textColor = isDark ? item['lightBg'] : item['color'];
    final Color cardBorderColor = isDark ? item['lightBg'].withOpacity(0.4) : item['color'].withOpacity(0.3);
    final Color cardBgColor = isDark
        ? item['lightBg'].withOpacity(0.12)
        : item['lightBg'].withOpacity(0.35);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cardBorderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: item['color'].withOpacity(isDark ? 0.1 : 0.08),
            blurRadius: 20,
            spreadRadius: 1,
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Text(
                        item['quote'],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          color: textColor,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          fontStyle: FontStyle.italic,
                          fontFamily: 'serif',
                          shadows: isDark
                              ? [
                            Shadow(
                              color: Colors.black.withOpacity(0.2),
                              offset: const Offset(1, 1),
                              blurRadius: 4,
                            )
                          ]
                              : [],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  "— ${item['author']}.",
                  style: TextStyle(
                    color: textColor.withOpacity(0.8),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}