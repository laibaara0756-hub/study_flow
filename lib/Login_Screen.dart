import 'dart:async';
import 'package:flutter/material.dart';
import 'package:study_flowproject/Language_Screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'AuthServices.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  bool isPasswordHidden = true;
  String? successMessage;

  // Splash Screen Theme Colors for Alignment
  static const Color darkBg = Color(0xFF0F172A);
  static const Color deepPurpleGlow = Color(0xFF6B21FF);
  static const Color accentCyan = Color(0xFF33E1ED);
  static const Color btnColor = Color(0xFF8B5CF6);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Styled Message Function (Errors ke liye)
  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.redAccent : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ✅ STRICT VALIDATION + SECURE LOGIN FUNCTION
  Future<void> loginUser() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage("All fields are required", isError: true);
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      _showMessage("Please enter a valid email address", isError: true);
      return;
    }

    if (password.length < 6) {
      _showMessage("Password must be at least 6 characters long", isError: true);
      return;
    }

    setState(() {
      isLoading = true;
      successMessage = null;
    });

    try {
      final user = await _authService.login(email, password);
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      if (user != null && user.uid != null && user.uid.toString().isNotEmpty) {
        emailController.clear();
        passwordController.clear();

        setState(() {
          isLoading = false;
          successMessage = "🎉 Login successfully!";
        });

        await Future.delayed(const Duration(milliseconds: 1500));

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LanguageSelectionScreen(),
            ),
          );
        }
      } else {
        setState(() => isLoading = false);
        _showMessage("No account found. Please Sign Up / Register first!", isError: true);
      }

    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => isLoading = false);

      if (e.code == 'user-not-found' || e.code == 'invalid-credential' || e.code == 'wrong-password') {
        _showMessage("No account found. Please Sign Up first!", isError: true);
      } else {
        _showMessage(e.message ?? "Login Failed. Try again!", isError: true);
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      _showMessage("Account not found. Please Register / Sign Up first!", isError: true);
    }
  }

  Widget buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? isPasswordHidden : false,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF8B5CF6)),
          suffixIcon: isPassword
              ? IconButton(
            icon: Icon(
              isPasswordHidden ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey,
            ),
            onPressed: () => setState(() => isPasswordHidden = !isPasswordHidden),
          )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: Stack(
        children: [
          // Decorative Glows
          Positioned(
            top: -80,
            right: -60,
            child: CircleAvatar(radius: 110, backgroundColor: deepPurpleGlow.withOpacity(0.2)),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: CircleAvatar(radius: 125, backgroundColor: Colors.purple.withOpacity(0.1)),
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [

                          // 🔥 SPLASH SCREEN LOGO LOOK (Resized to exact 80x80)
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              // Behind Glow
                              Container(
                                width: 75,
                                height: 75,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: deepPurpleGlow.withOpacity(0.4),
                                      blurRadius: 25,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              // Neon Container Frame
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF1A1D26), Color(0xFF0F1117)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20), // Kept proportional to size 80
                                  border: Border.all(
                                      color: accentCyan.withOpacity(0.4), width: 1.5),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: FittedBox(
                                    fit: BoxFit.cover,
                                    child: Image.asset(
                                      'assets/images/logo.png',
                                      errorBuilder: (context, error, stackTrace) =>
                                      const Padding(
                                        padding: EdgeInsets.all(12.0),
                                        child: Icon(Icons.broken_image, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          const Text("Study Flow", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                          const Text("Welcome Back 👋", style: TextStyle(color: Colors.white70, fontSize: 16)),
                          const SizedBox(height: 35),

                          // LOGIN CARD
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111827),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Column(
                              children: [
                                buildInputField(controller: emailController, hint: "Enter your email", icon: Icons.email_outlined),
                                buildInputField(controller: passwordController, hint: "Enter your password", icon: Icons.lock_outline, isPassword: true),

                                const SizedBox(height: 10),

                                // SIGN IN BUTTON
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: btnColor,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      elevation: 0,
                                    ),
                                    onPressed: isLoading ? null : loginUser,
                                    child: isLoading
                                        ? const SizedBox(height: 25, width: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                        : const Text("Sign In", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                  ),
                                ),

                                const SizedBox(height: 20),
                                const Text("OR", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 20),

                                // Safe Google Button
                                InkWell(
                                  onTap: () async {
                                    final user = await _authService.signInWithGoogle();

                                    if (!mounted) return;

                                    if (user != null && user.uid != null && user.uid.toString().isNotEmpty) {
                                      setState(() {
                                        successMessage = "🎉 Login successfully!";
                                      });
                                      await Future.delayed(const Duration(milliseconds: 1200));
                                      if (mounted) {
                                        Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(builder: (context) => const LanguageSelectionScreen())
                                        );
                                      }
                                    } else {
                                      _showMessage("Google Authentication Failed. Account not found!", isError: true);
                                    }
                                  },
                                  child: Container(
                                    height: 55,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.white12),
                                      color: const Color(0xFF1E293B),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.g_mobiledata, color: Colors.white, size: 35),
                                        SizedBox(width: 8),
                                        Text("Continue with Google", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Don't have an account? ", style: TextStyle(color: Colors.grey)),
                              GestureDetector(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupScreen())),
                                child: const Text("Sign Up", style: TextStyle(color: btnColor, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ✅ Bottom Success Message Panel
                if (successMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.green.shade700.withOpacity(0.15),
                      border: Border(
                        top: BorderSide(color: Colors.green.shade700.withOpacity(0.4), width: 1),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          successMessage!,
                          style: const TextStyle(
                            color: Colors.green,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension on String {
  get uid => null;
}