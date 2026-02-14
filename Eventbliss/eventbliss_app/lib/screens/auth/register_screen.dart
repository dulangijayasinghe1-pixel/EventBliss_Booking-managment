import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _userController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  bool _isPasswordVisible = false; // 👁️ toggle state

  // 🎨 Colors
  final Color primaryPurple = const Color(0xFF9575CD);
  final Color lightBlue = const Color(0xFF81D4FA);
  final Color buttonDeep = const Color(0xFF673AB7);

  void _handleRegister() async {
    final auth = context.read<AuthProvider>();
    final error = await auth.register(
      _nameController.text.trim(),
      _userController.text.trim(),
      _emailController.text.trim(),
      _passController.text,
    );

    if (error == null && mounted) {
      Navigator.pushNamed(context, '/otp_verify',
          arguments: _emailController.text);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? "Registration failed"),
          backgroundColor: buttonDeep,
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
      backgroundColor: Colors.grey.shade50,
      body: Stack(
        children: [
          // 🌊 Top Gradient Wave
          ClipPath(
            clipper: TopWaveClipper(),
            child: Container(
              height: h * 0.45,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryPurple, lightBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // 🔙 Back Button
          Positioned(
            top: 45,
            left: 15,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // MAIN CONTENT
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Container(
              height: h,
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),

                  const Text("Create Account")
                      .bold()
                      .fontSize(36)
                      .textColor(Colors.white),
                  const SizedBox(height: 8),
                  const Text("Join EventBliss and explore")
                      .fontSize(16)
                      .textColor(Colors.white70),

                  const SizedBox(height: 25),

                  Image.asset(
                    'assets/images/Sign up-cuate.png',
                    height: 140,
                  ).padding(bottom: 20),

                  _buildRegisterCard(isLoading),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have an account? ")
                          .textColor(Colors.black54),
                      const Text("Login")
                          .bold()
                          .textColor(buttonDeep)
                          .gestures(onTap: () => Navigator.pop(context)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🟢 Card
  Widget _buildRegisterCard(bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          _inputField("Full Name", Icons.badge_outlined, _nameController),
          _inputField("Username", Icons.person_outline, _userController),
          _inputField("Email", Icons.email_outlined, _emailController),

          // 🔐 Password with Eye Icon
          _passwordField(),

          const SizedBox(height: 15),

          isLoading
              ? const CircularProgressIndicator()
              : _registerButton(),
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
        decoration: _inputDecoration(hint, icon),
      ).padding(bottom: 18);

  // 👁️ Password Field
  Widget _passwordField() => TextField(
        controller: _passController,
        obscureText: !_isPasswordVisible,
        decoration: InputDecoration(
          hintText: "Password",
          prefixIcon: Icon(Icons.lock_outline,
              color: primaryPurple.withOpacity(0.6)),
          suffixIcon: IconButton(
            icon: Icon(
              _isPasswordVisible
                  ? Icons.visibility_off
                  : Icons.visibility,
              color: primaryPurple,
            ),
            onPressed: () {
              setState(() {
                _isPasswordVisible = !_isPasswordVisible;
              });
            },
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide:
                BorderSide(color: primaryPurple, width: 1.5),
          ),
        ),
      ).padding(bottom: 18);

  InputDecoration _inputDecoration(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        prefixIcon:
            Icon(icon, color: primaryPurple.withOpacity(0.6)),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide:
              BorderSide(color: primaryPurple, width: 1.5),
        ),
      );

  Widget _registerButton() => Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient:
              LinearGradient(colors: [buttonDeep, primaryPurple]),
        ),
        child: ElevatedButton(
          onPressed: _handleRegister,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25)),
          ),
          child: const Text(
            "SIGN UP",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
        ),
      );
}

// 🌊 Wave Clippers (unchanged)
class TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 60);
    path.quadraticBezierTo(
        size.width * 0.25, size.height, size.width * 0.5, size.height - 40);
    path.quadraticBezierTo(
        size.width * 0.75, size.height - 80, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
