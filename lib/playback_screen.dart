import 'package:flutter/material.dart';
import 'Home_Screen.dart';
import 'l10n/app_localizations.dart';

class PlaybackScreen extends StatefulWidget {
  final String title;

  const PlaybackScreen({super.key, required this.title});

  @override
  State<PlaybackScreen> createState() => _PlaybackScreenState();
}

class _PlaybackScreenState extends State<PlaybackScreen>
    with SingleTickerProviderStateMixin {
  String _selectedSpeed = '1x';
  final List<String> _speeds = ['0.5x', '0.75x', '1x', '1.25x', '1.5x', '1.75x', '2x'];

  bool isPlaying = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    setState(() {
      isPlaying = !isPlaying;
      if (isPlaying) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => StudyApp(
                              onLocaleChange: (Locale locale) {},
                            ),
                          ),
                              (route) => false,
                        );
                      },
                      child: _buildHeaderIcon(Icons.arrow_back_ios_new, theme),
                    ),
                    Text(
                      loc?.listen ?? "Playback",
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildHeaderIcon(Icons.share_outlined, theme),
                  ],
                ),

                const SizedBox(height: 30),

                // TOP PANEL (Dynamic Topic Details)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: _panelDecoration(theme),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.mic_outlined,
                          color: primaryColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.title.isNotEmpty
                            ? widget.title
                            : (loc?.periodicTableTrends ?? "Periodic Table Trends"),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loc?.chemistry ?? "Academic Lecture",
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTag(loc?.introduction ?? "Audio Summary", primaryColor),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // CONTROLS PANEL
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: _panelDecoration(theme),
                  child: Column(
                    children: [
                      // Animated Audio Waves
                      SizedBox(
                        height: 40,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(15, (i) {
                                double scale = isPlaying
                                    ? (0.3 + (_controller.value * ((i % 4) + 1) / 4))
                                    : 0.25;

                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 2),
                                  width: 3,
                                  height: 30,
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: scale,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isPlaying
                                            ? primaryColor.withOpacity(i == 7 ? 1.0 : 0.6)
                                            : theme.colorScheme.onSurface.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 15),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "00:02",
                            style: TextStyle(
                              color: theme.colorScheme.onSurface.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "03:45",
                            style: TextStyle(
                              color: theme.colorScheme.onSurface.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Player Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.skip_previous,
                              color: theme.colorScheme.onSurface, size: 28),
                          const SizedBox(width: 16),
                          Icon(Icons.replay_10,
                              color: theme.colorScheme.onSurface, size: 28),
                          const SizedBox(width: 16),

                          GestureDetector(
                            onTap: _togglePlayback,
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor: primaryColor,
                              child: Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),
                          Icon(Icons.forward_10,
                              color: theme.colorScheme.onSurface, size: 28),
                          const SizedBox(width: 16),
                          Icon(Icons.skip_next,
                              color: theme.colorScheme.onSurface, size: 28),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // SPEED PANEL
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: _panelDecoration(theme),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc?.playbackSpeed ?? "Playback Speed",
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _speeds
                            .map((s) => _buildSpeedBtn(s, theme, primaryColor))
                            .toList(),
                      ),

                      const SizedBox(height: 12),
                      Text(
                        loc?.normalSpeedDesc ?? "Normal playback speed",
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                _buildChaptersBtn(loc, theme, primaryColor),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon(IconData icon, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
      ),
      child: Icon(icon, color: theme.colorScheme.onSurface, size: 20),
    );
  }

  BoxDecoration _panelDecoration(ThemeData theme) {
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
    );
  }

  Widget _buildTag(String label, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildSpeedBtn(String speed, ThemeData theme, Color primaryColor) {
    bool isSelected = _selectedSpeed == speed;
    return GestureDetector(
      onTap: () => setState(() => _selectedSpeed = speed),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryColor : theme.dividerColor.withOpacity(0.1),
          ),
        ),
        child: Text(
          speed,
          style: TextStyle(
            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildChaptersBtn(AppLocalizations? loc, ThemeData theme, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _panelDecoration(theme),
      child: Row(
        children: [
          Icon(Icons.menu, color: theme.colorScheme.onSurface),
          const SizedBox(width: 12),
          Text(
            loc?.chapters ?? "Chapters",
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text("10", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, color: primaryColor),
        ],
      ),
    );
  }
}