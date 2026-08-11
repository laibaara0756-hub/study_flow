import 'package:flutter/material.dart';
import 'package:study_flowproject/Home_Screen.dart';
import 'package:study_flowproject/Notes_Screen.dart';
import 'l10n/app_localizations.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // Notification States
  bool generalNotif = true;
  bool studyReminders = true;
  bool lectureAlerts = true;
  bool quizResults = true;
  bool communityAlerts = false;

  final int _selectedIndex = 2;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: theme.colorScheme.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          loc?.notifications ?? 'Notifications',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: ListView(
          children: [
            const SizedBox(height: 10),
            _buildNotificationTile(
              title: loc?.generalNotificationsTitle ?? "General App Notifications",
              subtitle: loc?.generalNotificationsSub ?? "Keep general app notifications updated for you.",
              icon: Icons.notifications_none,
              value: generalNotif,
              onChanged: (val) => setState(() => generalNotif = val),
              accentColor: primaryColor,
              theme: theme,
            ),
            _buildNotificationTile(
              title: loc?.studyRemindersTitle ?? "Daily Study Reminders",
              subtitle: loc?.studyRemindersSub ?? "Track your study schedule with daily alerts.",
              icon: Icons.calendar_today,
              value: studyReminders,
              onChanged: (val) => setState(() => studyReminders = val),
              accentColor: primaryColor,
              theme: theme,
            ),
            _buildNotificationTile(
              title: loc?.lectureAlertsTitle ?? "New Lecture Alerts",
              subtitle: loc?.lectureAlertsSub ?? "Get notified as soon as a new lecture is uploaded.",
              icon: Icons.play_circle_outline,
              value: lectureAlerts,
              onChanged: (val) => setState(() => lectureAlerts = val),
              accentColor: primaryColor,
              theme: theme,
            ),
            _buildNotificationTile(
              title: loc?.quizResultsTitle ?? "Quiz Results",
              subtitle: loc?.quizResultsSub ?? "Instant updates on your performance and quiz scores.",
              icon: Icons.assignment_turned_in_outlined,
              value: quizResults,
              onChanged: (val) => setState(() => quizResults = val),
              accentColor: primaryColor,
              theme: theme,
            ),
            _buildNotificationTile(
              title: loc?.communityDiscussionsTitle ?? "Community Discussions",
              subtitle: loc?.communityDiscussionsSub ?? "Updates from your study groups and classmates.",
              icon: Icons.forum_outlined,
              value: communityAlerts,
              onChanged: (val) => setState(() => communityAlerts = val),
              accentColor: primaryColor,
              theme: theme,
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION WITH THEME ADAPTATION
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: theme.cardColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.5),
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == _selectedIndex) return;

          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => StudyApp(
                onLocaleChange: (Locale locale) {},
              )),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const NotesScreen()),
            );
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_filled),
            label: loc?.home ?? 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.menu_book),
            label: loc?.sources ?? 'Library',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: loc?.profile ?? 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Function(bool) onChanged,
    required Color accentColor,
    required ThemeData theme,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          if (value)
            BoxShadow(
              color: accentColor.withOpacity(0.05),
              blurRadius: 15,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: value ? accentColor : theme.colorScheme.onSurface.withOpacity(0.4),
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: value,
              activeColor: accentColor,
              activeTrackColor: accentColor.withOpacity(0.3),
              inactiveThumbColor: theme.colorScheme.onSurface.withOpacity(0.4),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}