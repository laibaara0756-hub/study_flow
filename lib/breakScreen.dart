import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BreakTimerScreen extends StatefulWidget {
  const BreakTimerScreen({Key? key}) : super(key: key);

  @override
  State<BreakTimerScreen> createState() => _BreakTimerScreenState();
}

class _BreakTimerScreenState extends State<BreakTimerScreen> {
  // Timer States
  Timer? _timer;
  int _remainingSeconds = 300; // Default 5 minutes (5 * 60)
  int _selectedMinutes = 5;
  bool _isRunning = false;

  // Preset Durations
  final List<int> _durations = [5, 10, 15, 20];

  void _startTimer() {
    if (_timer != null) {
      _timer!.cancel();
    }

    setState(() {
      _isRunning = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer!.cancel();
          _isRunning = false;
          _showBreakCompleteDialog();
        }
      });
    });
  }

  void _pauseTimer() {
    if (_timer != null) {
      _timer!.cancel();
    }
    setState(() {
      _isRunning = false;
    });
  }

  void _selectDuration(int minutes) {
    if (_isRunning) return; // Chalte timer par change nahi hoga
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    String minutesStr = minutes.toString().padLeft(2, '0');
    String secondsStr = seconds.toString().padLeft(2, '0');
    return "$minutesStr:$secondsStr";
  }

  void _showBreakCompleteDialog() {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🎉 Break Over!',
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
        content: Text(
          'Hope you feel refreshed and recharged now.',
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Awesome',
              style: TextStyle(color: theme.colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    if (_timer != null) _timer!.cancel();
    super.dispose();
  }

  // Helper for glassmorphic card decoration
  BoxDecoration _glassDecoration({
    required Color color,
    double opacity = 0.08,
    double borderOpacity = 0.15,
  }) {
    return BoxDecoration(
      color: color.withOpacity(opacity),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: color.withOpacity(borderOpacity), width: 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 15),

                // TOP BAR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: theme.colorScheme.onSurface,
                        size: 22,
                      ),
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          SystemNavigator.pop();
                        }
                      },
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.history_rounded,
                        color: theme.colorScheme.onSurface,
                        size: 26,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // HEADER TITLE
                Text(
                  'Break Timer',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Take a short break and recharge',
                  style: TextStyle(
                    fontSize: 15,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),

                const SizedBox(height: 25),

                // MAIN GLASS CLOCK DISPLAY
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
                  decoration: _glassDecoration(
                    color: theme.colorScheme.onSurface,
                    opacity: 0.04,
                    borderOpacity: 0.1,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.dark_mode, color: Colors.amberAccent, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            _isRunning ? "Stay relaxed ✨" : "Time to relax ✨",
                            style: TextStyle(
                              color: theme.colorScheme.onSurface.withOpacity(0.7),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(
                        _formatTime(_remainingSeconds),
                        style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // DURATION GRID (2x2 Glassy Colored Buttons)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 2.1,
                  ),
                  itemCount: _durations.length,
                  itemBuilder: (context, index) {
                    int mins = _durations[index];
                    bool isSelected = _selectedMinutes == mins;

                    // Dynamic color accents for grid choices
                    Color cardColor;
                    IconData iconData = Icons.access_time_filled_rounded;
                    if (index == 0) cardColor = const Color(0xFFFFD54F); // Yellow
                    else if (index == 1) cardColor = const Color(0xFFF48FB1); // Pink
                    else if (index == 2) cardColor = const Color(0xFF81C784); // Green
                    else cardColor = const Color(0xFF4FC3F7); // Blue

                    return GestureDetector(
                      onTap: () => _selectDuration(mins),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? cardColor.withOpacity(0.25)
                              : cardColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? cardColor : cardColor.withOpacity(0.25),
                            width: isSelected ? 2 : 1.2,
                          ),
                          boxShadow: isSelected
                              ? [
                            BoxShadow(
                              color: cardColor.withOpacity(0.2),
                              blurRadius: 10,
                              spreadRadius: 1,
                            )
                          ]
                              : [],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(iconData, color: cardColor, size: 22),
                            const SizedBox(width: 10),
                            Text(
                              "$mins min",
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),

                // MAIN ACTION BUTTON (Theme Gradient)
                GestureDetector(
                  onTap: _isRunning ? _pauseTimer : _startTimer,
                  child: Container(
                    width: double.infinity,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        colors: [
                          accentColor,
                          accentColor.withOpacity(0.8),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withOpacity(0.35),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: theme.colorScheme.onPrimary,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isRunning ? 'Pause Break' : 'Start Break',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // BREAK IDEAS PANEL
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: _glassDecoration(
                    color: accentColor,
                    opacity: 0.05,
                    borderOpacity: 0.15,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('💡', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Text(
                            'Break Ideas',
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildIdeaRow(Colors.amber, 'Stretch your body', theme),
                      _buildIdeaRow(Colors.pinkAccent, 'Drink some water', theme),
                      _buildIdeaRow(Colors.greenAccent, 'Close your eyes', theme),
                      _buildIdeaRow(Colors.lightBlueAccent, 'Take deep breaths', theme),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // BOTTOM REMINDER BAR
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: _glassDecoration(
                    color: theme.colorScheme.onSurface,
                    opacity: 0.03,
                    borderOpacity: 0.08,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite, color: accentColor, size: 18),
                      const SizedBox(width: 10),
                      Text(
                        'Remember: You deserve a break!',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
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
      ),
    );
  }

  Widget _buildIdeaRow(Color dotColor, String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.65),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}