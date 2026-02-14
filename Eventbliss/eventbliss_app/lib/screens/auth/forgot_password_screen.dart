import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/auth_provider.dart';
import '../../app_routes.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();

  // 🎨 High-End Palette
  final Color primaryPurple = const Color(0xFF9575CD);
  final Color lightBlue = const Color(0xFF81D4FA);
  final Color buttonDeep = const Color(0xFF673AB7);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🌊 Top Artistic Wave
          ClipPath(
            clipper: ArtisticWaveClipper(),
            child: Container(
              height: h * 0.35,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryPurple, lightBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // Back Button
          Positioned(
            top: 45,
            left: 15,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Container(
              height: h,
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  SizedBox(height: h * 0.12),

                  // ✨ Header Text
                  const Text("Reset Password")
                      .fontSize(16)
                      .textColor(Colors.white.withOpacity(0.9))
                      .letterSpacing(2),
                  const Text("Recovery")
                      .fontSize(40)
                      .bold()
                      .textColor(Colors.white),

                  const SizedBox(height: 30),

                  // 🖼 Illustration
                  Image.asset(
                    'assets/images/Forgot password-cuate.png',
                    height: 180,
                    fit: BoxFit.contain,
                  ).padding(bottom: 25),

                  // 🟢 Recovery Card
                  _buildRecoveryCard(isLoading),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryCard(bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text("Forgot Password?")
              .fontSize(22)
              .bold()
              .textColor(Colors.black87)
              .padding(bottom: 10),
          
          const Text("Enter your email to receive a reset code.")
              .fontSize(14)
              .textColor(Colors.black45)
              .textAlignment(TextAlign.center)
              .padding(bottom: 25),

          _inputField("Email Address", Icons.email_outlined, _emailController),

          const SizedBox(height: 10),

          isLoading
              ? const Center(child: CircularProgressIndicator())
              : _sendCodeButton(),
        ],
      ),
    );
  }

  Widget _inputField(String hint, IconData icon, TextEditingController ctr) =>
      TextField(
        controller: ctr,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: Icon(icon, color: primaryPurple.withOpacity(0.5), size: 22),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Colors.grey.shade100),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: primaryPurple.withOpacity(0.5), width: 1.5),
          ),
        ),
      ).padding(bottom: 20);

  Widget _sendCodeButton() => Container(
        width: double.infinity,
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: [buttonDeep, primaryPurple]),
          boxShadow: [
            BoxShadow(
              color: buttonDeep.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () async {
            final email = _emailController.text.trim();
            if (email.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter your email")));
              return;
            }
            final success = await context.read<AuthProvider>().requestReset(email);
            if (success && context.mounted) {
              Navigator.pushNamed(
                context,
                AppRoutes.resetPassword,
                arguments: email,
              );
            } else if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("User not found or connection error")),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text(
            "SEND CODE",
            style: TextStyle(
              fontSize: 16, 
              fontWeight: FontWeight.bold, 
              color: Colors.white,
              letterSpacing: 1.2
            ),
          ),
        ),
      );
}

// 🌊 Artistic Wave Clipper (Matches Register Screen)
class ArtisticWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40);
    path.cubicTo(
      size.width * 0.3, size.height + 20, 
      size.width * 0.7, size.height - 80, 
      size.width, size.height - 40
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}