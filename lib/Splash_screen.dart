import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'login_screen.dart';

class StudyFlowSplashScreen extends StatefulWidget {
  const StudyFlowSplashScreen({super.key});

  @override
  State<StudyFlowSplashScreen> createState() => _StudyFlowSplashScreenState();
}

class _StudyFlowSplashScreenState extends State<StudyFlowSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _logoPulseController;

  static const Color darkBg = Color(0xFF0C0E14);
  static const Color magentaGlow = Color(0xFFC714AD);
  static const Color deepPurpleGlow = Color(0xFF6B21FF);
  static const Color btnColor = Color(0xFF7B39FD);
  static const Color chipBg = Color(0xFF1E1045);
  static const Color chipText = Color(0xFFBB86FC);
  static const Color accentCyan = Color(0xFF33E1ED);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();

    _logoPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  // 🚀 SAFE NAVIGATION FUNCTION: Jo animation ko rok kar safely navigate karega
  void _safeNavigate(Widget targetScreen) {
    // Pehle chalte hue controllers ko stop karo taake element desync na ho
    if (_controller.isAnimating) _controller.stop();
    if (_logoPulseController.isAnimating) _logoPulseController.stop();

    // Check karo k widget tree me screen abhi active hai ya nahi
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => targetScreen),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _logoPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: darkBg,
      body: Stack(
        children: [
          // Background Animated Rotation
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              // SAFE CHECK: Agar controller already dispose ya stop ho rha ho toh wrap na karein
              if (!_controller.isAnimating) return child ?? const SizedBox();
              return Transform.rotate(
                angle: _controller.value * 2 * math.pi,
                child: child,
              );
            },
            child: Opacity(
              opacity: 0.08,
              child: CustomPaint(
                size: Size.infinite,
                painter: AbstractBackgroundPainter(),
              ),
            ),
          ),

          // Top Glow Effect
          Positioned(
            top: screenHeight * 0.12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                height: 400,
                width: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      deepPurpleGlow.withOpacity(0.2),
                      darkBg.withOpacity(0.0),
                    ],
                    stops: const [0.2, 0.8],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 35),
              child: Column(
                children: [
                  const Spacer(flex: 5),

                  // Logo Section with Pulse Animation
                  ScaleTransition(
                    scale: Tween(begin: 1.0, end: 1.08).animate(
                      CurvedAnimation(
                          parent: _logoPulseController,
                          curve: Curves.easeInOut),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer Glow
                        Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: deepPurpleGlow.withOpacity(0.3),
                                blurRadius: 40,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                        ),

                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1A1D26), Color(0xFF0F1117)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(35),
                            border: Border.all(
                                color: accentCyan.withOpacity(0.3), width: 2),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(35),
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: Transform.scale(
                                scale: 1.0,
                                child: Image.asset(
                                  'assets/images/logo.png',
                                  errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.broken_image, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 45),
                  const Text(
                    'Study Flow',
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Learn Smart, Grow Fast',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[500],
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Features Chips
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildInteractiveChip('AI Notes', Icons.description_rounded),
                      _buildInteractiveChip('Smart Quiz', Icons.quiz_rounded),
                      _buildInteractiveChip('OCR Scan', Icons.document_scanner_rounded),
                    ],
                  ),

                  const Spacer(flex: 4),

                  // Get Started Button
                  GestureDetector(
                    onTap: () {
                      // 🔥 FIXED: Safe navigation call kiya
                      _safeNavigate(LoginScreen());
                    },
                    child: Container(
                      width: double.infinity,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [btnColor, deepPurpleGlow],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: btnColor.withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'Get Started'.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Bottom Links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Already have an account? ",
                          style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      GestureDetector(
                        onTap: () {
                          // 🔥 FIXED: Safe navigation call kiya
                          _safeNavigate(LoginScreen());
                        },
                        child: const Text("Sign In",
                            style: TextStyle(
                              color: chipText,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text("Skip for now",
                      style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveChip(String label, IconData icon) {
    bool isTapped = false;
    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTapDown: (_) => setState(() => isTapped = true),
          onTapUp: (_) => setState(() => isTapped = false),
          onTapCancel: () => setState(() => isTapped = false),
          onTap: () {},
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isTapped ? deepPurpleGlow.withOpacity(0.3) : chipBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isTapped ? chipText : btnColor.withOpacity(0.4),
                width: 1.5,
              ),
              boxShadow: isTapped
                  ? [
                BoxShadow(
                  color: deepPurpleGlow.withOpacity(0.8),
                  blurRadius: 15,
                  spreadRadius: 2,
                )
              ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: isTapped ? Colors.white : chipText),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isTapped ? Colors.white : chipText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AbstractBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final path = Path();
    for (var i = 0; i < 5; i++) {
      path.addOval(Rect.fromCenter(
          center: Offset(size.width * 0.5, size.height * 0.5),
          width: size.width * (0.8 + i * 0.2),
          height: size.height * (0.6 + i * 0.1)));
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}