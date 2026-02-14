import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/auth_provider.dart';
import '../../app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();

  bool _obscurePassword = true; // 👁 password toggle

  // 🎨 Refined Color Palette
  final Color purple = const Color(0xFFB39DDB);
  final Color blue = const Color(0xFF90CAF9);
  final Color deepPurple = const Color(0xFF7E57C2);
  final Color deepBlue = const Color(0xFF42A5F5);

  void _handleLogin() async {
    final auth = context.read<AuthProvider>();
    final error = await auth.login(
      _userController.text.trim(),
      _passController.text,
    );

    if (error == null && mounted) {
      Navigator.pushReplacementNamed(
        context,
        auth.userRole.toUpperCase() == 'ADMIN'
            ? AppRoutes.adminDashboard
            : AppRoutes.userDashboard,
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? "Invalid credentials"),
          backgroundColor: deepPurple,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🌊 TOP WAVE BACKGROUND
          ClipPath(
            clipper: WaveClipper(),
            child: Container(
              height: h * 0.45,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [purple, blue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // 🌊 BOTTOM-RIGHT ORGANIC WAVE
          Positioned(
            bottom: -20,
            right: -20,
            child: ClipPath(
              clipper: CornerBlobClipper(),
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      blue.withOpacity(0.4),
                      purple.withOpacity(0.6)
                    ],
                    begin: Alignment.bottomRight,
                    end: Alignment.topLeft,
                  ),
                ),
              ),
            ),
          ),

          // MAIN CONTENT
          SingleChildScrollView(
            child: Container(
              height: h,
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  const SizedBox(height: 70),

                  const Text("Welcome to")
                      .fontSize(20)
                      .textColor(Colors.white.withOpacity(0.9)),
                  const Text("EventBliss")
                      .fontSize(42)
                      .bold()
                      .textColor(Colors.white),

                  const SizedBox(height: 30),

                  Image.asset(
                    'assets/images/Login-cuat.png',
                    height: 180,
                    fit: BoxFit.contain,
                  ).padding(bottom: 30),

                  _modernLoginCard(isLoading),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modernLoginCard(bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Login").fontSize(24).bold().padding(bottom: 20),

          _inputField("Username", Icons.person_outline, _userController),
          _passwordField(),

          const Text("Forgot password?")
              .fontSize(13)
              .textColor(deepPurple)
              .alignment(Alignment.centerRight)
              .gestures(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.forgotPassword),
              )
              .padding(bottom: 25),

          isLoading
              ? const Center(child: CircularProgressIndicator())
              : _loginButton(),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("No account? ").textColor(Colors.black54),
              const Text("Sign Up")
                  .bold()
                  .textColor(deepPurple)
                  .gestures(
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.register),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _inputField(
    String hint,
    IconData icon,
    TextEditingController ctr,
  ) =>
      TextField(
        controller: ctr,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: purple, size: 22),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: purple),
          ),
        ),
      ).padding(bottom: 16);

  /// 👁 PASSWORD FIELD WITH EYE ICON
  Widget _passwordField() => TextField(
        controller: _passController,
        obscureText: _obscurePassword,
        decoration: InputDecoration(
          hintText: "Password",
          prefixIcon: Icon(Icons.lock_outline, color: purple, size: 22),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: deepPurple,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: purple),
          ),
        ),
      ).padding(bottom: 16);

  Widget _loginButton() => Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(colors: [deepPurple, deepBlue]),
          boxShadow: [
            BoxShadow(
              color: deepBlue.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: ElevatedButton(
          onPressed: _handleLogin,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text(
            "LOGIN",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.1,
            ),
          ),
        ),
      );
}

/// 🌊 TOP WAVE CLIPPER
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(
        size.width * 0.25, size.height, size.width * 0.5, size.height - 40);
    path.quadraticBezierTo(size.width * 0.75, size.height - 80, size.width,
        size.height - 30);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// 🌊 CORNER BLOB CLIPPER
class CornerBlobClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width, size.height);
    path.lineTo(size.width * 0.2, size.height);
    path.quadraticBezierTo(
        0, size.height * 0.7, size.width * 0.3, size.height * 0.4);
    path.quadraticBezierTo(
        size.width * 0.6, size.height * 0.1, size.width, 0);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
