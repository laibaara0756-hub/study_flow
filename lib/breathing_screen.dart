import 'dart:async';
import 'package:flutter/material.dart';

class BreathingExerciseScreen extends StatefulWidget {
  const BreathingExerciseScreen({Key? key}) : super(key: key);

  @override
  State<BreathingExerciseScreen> createState() => _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  // States: 'IDLE', 'IN', 'HOLD_IN', 'OUT', 'HOLD_OUT'
  String _currentPhase = 'IDLE';
  String _guidanceText = 'Ready to begin?';
  bool _isPlaying = false;
  Timer? _phaseTimer;
  int _cycleCount = 0;

  @override
  void initState() {
    super.initState();

    // Setup Animation Controller for smooth scale handling
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4), // Variable runtime driven manually
    );

    _scaleAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  // Master controller managing the 4-4-4-4 Box Breathing cycle rhythm
  void _startBreathingCycle() {
    if (!mounted) return;

    _isPlaying = true;
    _cycleCount = 0;
    _executeInPhase();
  }

  void _executeInPhase() {
    if (!_isPlaying) return;
    setState(() {
      _currentPhase = 'IN';
      _guidanceText = 'Breathe In... 🌬️';
    });
    _animationController.animateTo(1.0, duration: const Duration(seconds: 4));

    _phaseTimer = Timer(const Duration(seconds: 4), () {
      _executeHoldInPhase();
    });
  }

  void _executeHoldInPhase() {
    if (!_isPlaying) return;
    setState(() {
      _currentPhase = 'HOLD_IN';
      _guidanceText = 'Hold it... ✋';
    });

    _phaseTimer = Timer(const Duration(seconds: 4), () {
      _executeOutPhase();
    });
  }

  void _executeOutPhase() {
    if (!_isPlaying) return;
    setState(() {
      _currentPhase = 'OUT';
      _guidanceText = 'Breathe Out... 💨';
    });
    _animationController.animateTo(0.65, duration: const Duration(seconds: 4));

    _phaseTimer = Timer(const Duration(seconds: 4), () {
      _executeHoldOutPhase();
    });
  }

  void _executeHoldOutPhase() {
    if (!_isPlaying) return;
    setState(() {
      _currentPhase = 'HOLD_OUT';
      _guidanceText = 'Rest... 😴';
    });

    _phaseTimer = Timer(const Duration(seconds: 4), () {
      _cycleCount++;
      _executeInPhase(); // Loop back seamlessly
    });
  }

  void _pauseBreathingCycle() {
    _phaseTimer?.cancel();
    _animationController.stop();
    setState(() {
      _isPlaying = false;
      _currentPhase = 'IDLE';
      _guidanceText = 'Exercise Paused';
    });
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 15),

              // TOP ROW BAR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new, color: theme.colorScheme.onSurface, size: 22),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    _isPlaying ? "Cycles: $_cycleCount" : "",
                    style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6), fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // TITLE REGION
              Text(
                'Breathing Exercise',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface, letterSpacing: 0.8),
              ),
              const SizedBox(height: 6),
              Text(
                'Follow the circle and breathe slowly',
                style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface.withOpacity(0.6)),
              ),

              const SizedBox(height: 40),

              // DYNAMIC RESPONSIVE BREATHING MECHANISM CARDS (CONTAINER)
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [

                        // Ring Step Indicators UI Layout Track
                        CustomPaint(
                          size: const Size(double.infinity, double.infinity),
                          painter: BreathingTrackPainter(
                            currentPhase: _currentPhase,
                            trackColor: theme.colorScheme.onSurface.withOpacity(0.08),
                            accentColor: accentColor,
                          ),
                        ),

                        // Dynamic Text Guidances Layout positions mapping
                        _buildGuidanceLabel('IN', Alignment.topCenter, _currentPhase == 'IN', theme),
                        _buildGuidanceLabel('HOLD', Alignment.centerRight, _currentPhase == 'HOLD_IN', theme),
                        _buildGuidanceLabel('OUT', Alignment.bottomCenter, _currentPhase == 'OUT', theme),
                        _buildGuidanceLabel('HOLD', Alignment.centerLeft, _currentPhase == 'HOLD_OUT', theme),

                        // Animated Pulsing Breathing Ring Sphere
                        AnimatedBuilder(
                          animation: _scaleAnimation,
                          builder: (context, child) {
                            double radiusFactor = _scaleAnimation.value;
                            return Container(
                              width: 200 * radiusFactor,
                              height: 200 * radiusFactor,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accentColor.withOpacity(0.08),
                                border: Border.all(
                                  color: accentColor.withOpacity(_currentPhase == 'HOLD_IN' ? 0.8 : 0.35),
                                  width: _currentPhase == 'HOLD_IN' ? 4 : 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: accentColor.withOpacity(_isPlaying ? 0.2 * radiusFactor : 0.05),
                                    blurRadius: 30 * radiusFactor,
                                    spreadRadius: 2,
                                  )
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.air_rounded, // Lungs substitute element visually
                                  size: 55 * radiusFactor,
                                  color: _currentPhase == 'IN'
                                      ? Colors.tealAccent
                                      : _currentPhase == 'OUT'
                                      ? Colors.lightBlueAccent
                                      : theme.colorScheme.onSurface.withOpacity(0.7),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // STATE DRIVEN MIDDLE INSTRUCTION BAR text
              Text(
                _guidanceText,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface, letterSpacing: 0.5),
              ),

              const SizedBox(height: 50),

              // CORE INTERACTIVE CONTROL ELEMENT PILLED TRIGGER BUTTON
              GestureDetector(
                onTap: _isPlaying ? _pauseBreathingCycle : _startBreathingCycle,
                child: Container(
                  width: double.infinity,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      colors: _isPlaying
                          ? [accentColor, accentColor.withOpacity(0.8)]
                          : [accentColor.withOpacity(0.7), accentColor],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(_isPlaying ? 0.4 : 0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_arrow_rounded,
                        color: theme.colorScheme.onPrimary,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _isPlaying ? 'Pause Breathing II' : 'Start Breathing',
                        style: TextStyle(color: theme.colorScheme.onPrimary, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // GLASSMORPHIC REASSURANCE BANNER FOOTER CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: theme.dividerColor.withOpacity(0.1), width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.favorite_rounded, color: Color(0xFFFF7597), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your well-being is the engine of your success.',
                        style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Small helper layout injector mapping positional labels text nodes
  Widget _buildGuidanceLabel(String text, Alignment alignment, bool isActive, ThemeData theme) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(25.0),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: isActive ? 1.0 : 0.25,
          child: Text(
            text,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isActive ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                letterSpacing: 1.5
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Painter mapping system tracking circles paths & highlighters arcs
class BreathingTrackPainter extends CustomPainter {
  final String currentPhase;
  final Color trackColor;
  final Color accentColor;

  BreathingTrackPainter({
    required this.currentPhase,
    required this.trackColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 40;

    final basePaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    // Draw full circular pipeline background tracks mesh first
    canvas.drawCircle(center, radius, basePaint);

    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6;

    // Conditionally color match targeted path quadrants arcs mappings rings
    if (currentPhase == 'IN') {
      highlightPaint.color = accentColor;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -1.57, 1.57, false, highlightPaint);
    } else if (currentPhase == 'HOLD_IN') {
      highlightPaint.color = Colors.amberAccent;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 0, 1.57, false, highlightPaint);
    } else if (currentPhase == 'OUT') {
      highlightPaint.color = Colors.lightBlueAccent;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 1.57, 1.57, false, highlightPaint);
    } else if (currentPhase == 'HOLD_OUT') {
      highlightPaint.color = Colors.purpleAccent;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 3.14, 1.57, false, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant BreathingTrackPainter oldDelegate) {
    return oldDelegate.currentPhase != currentPhase || oldDelegate.trackColor != trackColor;
  }
}