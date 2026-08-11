import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'AppStateProvider.dart';
import 'Edit_profile.dart';
import 'Notification_Screen.dart';
import 'Student_feedback.dart';
import 'l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  final bool isDark;
  final String studentName;
  final int averageScore;
  final Function(String) onNameChanged;
  final Function(int) onScoreChanged;

  const ProfileScreen({
    super.key,
    required this.isDark,
    required this.studentName,
    required this.averageScore,
    required this.onNameChanged,
    required this.onScoreChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  Uint8List? _webImage;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _loadSavedImage();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  Future<void> _loadSavedImage() async {
    final prefs = await SharedPreferences.getInstance();
    String? imagePath = prefs.getString('profile_image_path');
    if (imagePath != null && !kIsWeb) {
      if (!mounted) return;
      setState(() {
        _imageFile = File(imagePath);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();

      if (kIsWeb) {
        _webImage = await pickedFile.readAsBytes();
      } else {
        _imageFile = File(pickedFile.path);
        await prefs.setString('profile_image_path', pickedFile.path);
      }

      if (!mounted) return;
      setState(() {});
    }
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_image_path');

    if (mounted) {
      widget.onNameChanged('Laiba Sabir');
      widget.onScoreChanged(85);

      try {
        final appState = Provider.of<AppStateProvider>(context, listen: false);
        appState.updateName('Laiba Sabir');
        appState.updateScore(85);
      } catch (e) {
        debugPrint("Provider error caught safely: $e");
      }

      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    final bgColor = widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final cardColor = widget.isDark ? const Color(0xFF1E293B) : Colors.white;
    final primaryTextColor = widget.isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryTextColor = widget.isDark ? Colors.white38 : Colors.black54;
    const accentColor = Color(0xFF6C63FF);

    final double clampedScoreProgress = (widget.averageScore / 100.0).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          loc?.profile ?? "My Profile",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryTextColor),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryTextColor, size: 20),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          Theme(
            data: Theme.of(context).copyWith(cardColor: cardColor),
            child: PopupMenuButton<String>(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              icon: Icon(Icons.more_vert, color: primaryTextColor),
              onSelected: (value) {
                if (value == 'logout') {
                  _handleLogout();
                }
              },
              itemBuilder: (context) => [
                _buildPopupItem('settings', loc?.settings ?? 'Settings', Icons.settings, primaryTextColor),
                _buildPopupItem('language', loc?.language ?? 'Language', Icons.language, primaryTextColor),
                const PopupMenuDivider(),
                _buildPopupItem('logout', loc?.logout ?? 'Logout', Icons.logout, Colors.redAccent),
              ],
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Stack(
                children: [
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: accentColor, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withOpacity(0.3 * _controller.value),
                              blurRadius: 20 + (10 * _controller.value),
                              spreadRadius: 2 * _controller.value,
                            )
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: CircleAvatar(
                      radius: 65,
                      backgroundColor: cardColor,
                      backgroundImage: kIsWeb
                          ? (_webImage != null ? MemoryImage(_webImage!) : null)
                          : (_imageFile != null ? FileImage(_imageFile!) : null),
                      child: (_imageFile == null && _webImage == null)
                          ? Icon(Icons.person, size: 60, color: accentColor.withOpacity(0.5))
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 5,
                    right: 5,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(color: accentColor, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Text(
              widget.studentName.isNotEmpty ? widget.studentName : (loc?.userName ?? 'Laiba Sabir'),
              style: TextStyle(color: primaryTextColor, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(loc?.studentCsDept ?? 'Student | CS Department', style: TextStyle(color: secondaryTextColor, fontSize: 14)),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard('12', loc?.courses ?? 'Courses', cardColor, accentColor, primaryTextColor),
                _buildStatCard('${widget.averageScore}%', loc?.attendance ?? 'Attendance', cardColor, Colors.orangeAccent, primaryTextColor),
                _buildStatCard('24', loc?.badges ?? 'Badges', cardColor, Colors.cyanAccent, primaryTextColor),
              ],
            ),

            const SizedBox(height: 35),
            _buildSectionHeader(loc?.weeklyGoals ?? 'WEEKLY GOALS', accentColor, primaryTextColor),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Column(
                children: [
                  _buildGoalRow(loc?.uiDesignQuiz ?? "UI Design Quiz", 0.8, accentColor, primaryTextColor),
                  const SizedBox(height: 15),
                  _buildGoalRow(loc?.dartAdvance ?? "Dart Advance", clampedScoreProgress, Colors.orangeAccent, primaryTextColor),
                ],
              ),
            ),

            const SizedBox(height: 30),
            _buildSectionHeader(loc?.accountSettings ?? 'ACCOUNT SETTINGS', accentColor, primaryTextColor),
            _buildSettingTile(
              icon: Icons.person_outline,
              title: loc?.editProfile ?? 'Edit Profile',
              cardColor: cardColor,
              txtColor: primaryTextColor,
              subTxtColor: secondaryTextColor,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                );
              },
            ),
            _buildSettingTile(
              icon: Icons.notifications_none,
              title: loc?.notifications ?? 'Notifications',
              cardColor: cardColor,
              txtColor: primaryTextColor,
              subTxtColor: secondaryTextColor,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationScreen())),
            ),
            _buildSettingTile(
              icon: Icons.shield_outlined,
              title: loc?.studentsFeedback ?? 'Students Feedback',
              cardColor: cardColor,
              txtColor: primaryTextColor,
              subTxtColor: secondaryTextColor,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentFeedbackScreen())),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required Color cardColor,
    required Color txtColor,
    required Color subTxtColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: txtColor),
        title: Text(title, style: TextStyle(color: txtColor, fontSize: 15)),
        trailing: Icon(Icons.arrow_forward_ios, color: subTxtColor, size: 14),
        onTap: onTap,
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(String value, String title, IconData icon, Color color) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Text(title, style: TextStyle(color: color, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildGoalRow(String title, double progress, Color color, Color txtColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(color: txtColor, fontWeight: FontWeight.w500)),
            Text("${(progress * 100).toInt()}%", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            color: color,
            backgroundColor: color.withOpacity(0.1),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String v, String l, Color cardColor, Color color, Color txtColor) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Text(v, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
          Text(l, style: TextStyle(color: txtColor.withOpacity(0.6), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color accent, Color txtColor) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          title,
          style: TextStyle(color: txtColor.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
      ),
    );
  }
}