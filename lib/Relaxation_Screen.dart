import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:study_flowproject/Explore_Sound.dart';

import 'Motivationalboost_screen.dart';
import 'breakScreen.dart';
import 'breathing_screen.dart';


class RelaxationScreen extends StatelessWidget {
  const RelaxationScreen({Key? key}) : super(key: key);

  // Specified static background color
  static const backgroundColor = Color(0xFF0F111A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            key: const ValueKey('relax_scroll_view'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top Custom Action Bar (Updated with Clean Settings Icon)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left Side: Back Button
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.05),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),

                    // Right Side: Minimalist Settings Option
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.05),
                      child: IconButton(
                        icon: const Icon(Icons.settings_outlined, color: Colors.white),
                        onPressed: () {
                          // TODO: Open Relax Mode Settings
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Moon Icon & Header Text (As seen in relax mode.png)
                const Icon(
                  Icons.bedtime_rounded,
                  size: 60,
                  color: Color(0xFFFFD700), // Glowing Yellow Moon
                ),
                const SizedBox(height: 10),
                const Text(
                  "Relax Mode",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "Take a break & recharge",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 25),

                // 2x2 Grid Layout for Clickable Features
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.72, // Maintained for content fitting
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    // 1. Calm Music Card (Pink Theme) - Navigation Activated
                    _buildGlassCard(
                      title: "Calm Music",
                      subtitle: "Listen to relaxing sounds and improve focus.",
                      icon: Icons.headphones_rounded,
                      accentColor: const Color(0xFFFF7597), // Soft Neon Pink
                      buttonText: "Explore Sounds",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ExploreSound()),
                        );
                      },
                    ),

                    // 2. Break Timer Card (Blue Theme) - Navigation Activated
                    _buildGlassCard(
                      title: "Break Timer",
                      subtitle: "Take a short break. Your mind will thank you!",
                      icon: Icons.timer_outlined,
                      accentColor: const Color(0xFF52B6FF), // Soft Neon Blue
                      buttonText: "Start Timer",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const BreakTimerScreen()),
                        );
                      },
                      // Custom inner elements for timer choices
                      customChild: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        key: const ValueKey('timer_options'),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildTimeBadge("5m"),
                            _buildTimeBadge("10m"),
                            _buildTimeBadge("15m"),
                          ],
                        ),
                      ),
                    ),

                    // 3. Breathing Exercise Card (Teal Theme) - Navigation Activated
                    _buildGlassCard(
                      title: "Breathing Exercise",
                      subtitle: "Follow the circle and breathe slowly.",
                      icon: Icons.air_rounded,
                      accentColor: const Color(0xFF00F2FE), // Cyan / Teal Glow
                      buttonText: "Start Breathing",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) =>
                                BreathingExerciseScreen()),
                          );
                        }
                    ),


                    // 4. Motivation Boost Card (Yellow Theme) - Navigation Activated
                    _buildGlassCard(
                      title: "Motivation Boost",
                      subtitle: "Read inspiring quotes to boost your mood.",
                      icon: Icons.lightbulb_outline_rounded,
                      accentColor: const Color(0xFFFFB800), // Soft Neon Gold
                      buttonText: "Get a Quote",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const MotivationBoostScreen()),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Bottom Banner: "You deserve a break"
                _buildBottomBanner(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Master UI Engine for Glassmorphic Glow Cards
  Widget _buildGlassCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required String buttonText,
    required VoidCallback onTap,
    Widget? customChild,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.04), // Dark translucent shift
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: accentColor.withOpacity(0.15), // Neon-border effect
              width: 1.5,
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon Layer
              Center(
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: accentColor.withOpacity(0.12),
                  child: Icon(icon, color: accentColor, size: 26),
                ),
              ),
              const SizedBox(height: 10),

              // Title text
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),

              // Subtitle summary text
              Expanded(
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.5), height: 1.3),
                ),
              ),

              // Dynamic Insertion Point (For Break Timer Buttons)
              if (customChild != null) customChild,

              const SizedBox(height: 6),

              // Pill Shape Neon Accent Action Button (Fully Clickable)
              InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: accentColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        buttonText,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accentColor),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, size: 14, color: accentColor),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Small Time Choice Widget Helper
  static Widget _buildTimeBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, color: Colors.white70, fontWeight: FontWeight.w600),
      ),
    );
  }

  // Bottom Banner Component Mirroring relax mode.png Layout
  Widget _buildBottomBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFBD93F9).withOpacity(0.05), // Light purple glass tint
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFBD93F9).withOpacity(0.15), width: 1.5),
        ),
        child: Row(
          children: [
            // Floating Heart Container
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFFFF7597).withOpacity(0.15),
              child: const Icon(Icons.favorite_rounded, color: Color(0xFFFF7597), size: 24),
            ),
            const SizedBox(width: 16),

            // Banner Copy text elements
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Text(
                        "You deserve a break ",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text("💛", style: TextStyle(fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "A refreshed mind learns faster.",
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5)),
                  ),
                ],
              ),
            ),

            // Minimalist Nature Icon Accent
            Icon(
              Icons.local_florist_outlined,
              color: const Color(0xFFBD93F9).withOpacity(0.3),
              size: 32,
            ),
          ],
        ),
      ),
    );
  }
}







