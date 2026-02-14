import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/auth_provider.dart';
import '../../app_routes.dart';

class OtpVerifyScreen extends StatelessWidget {
  final String email;
  OtpVerifyScreen({super.key, required this.email});

  final _otpController = TextEditingController();

  final Color primaryPurple = const Color(0xFF9575CD);
  final Color lightBlue = const Color(0xFF81D4FA);
  final Color buttonDeep = const Color(0xFF673AB7);

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Stack(
        children: [
          // 🌊 Gradient Header
          ClipPath(
            clipper: TopWaveClipper(),
            child: Container(
              height: h * 0.35,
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
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              margin: EdgeInsets.only(top: h * 0.15),
              child: Column(
                children: [
                  // ✨ Header
                  const Text("Verify Email")
                      .bold()
                      .fontSize(32)
                      .textColor(Colors.white),
                  Text("Code sent to $email")
                      .fontSize(16)
                      .textColor(Colors.white70)
                      .padding(bottom: 25),

                  // 🖼 Illustration
                  Image.asset(
                    'assets/images/Two factor authentication-pana.png',
                    height: 140,
                    fit: BoxFit.contain,
                  ).padding(bottom: 20),

                  // 🟢 Card
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(35),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 25,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text("Enter the 6-digit code")
                            .bold()
                            .fontSize(18)
                            .padding(bottom: 20),
                        TextField(
                          controller: _otpController,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 8,
                            color: Colors.black87,
                          ),
                          decoration: InputDecoration(
                            hintText: "000000",
                            hintStyle: const TextStyle(letterSpacing: 2, color: Colors.grey),
                            fillColor: Colors.grey[50],
                            filled: true,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: Colors.grey.shade200),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: primaryPurple, width: 1.5),
                            ),
                          ),
                        ).width(250).alignment(Alignment.center).padding(bottom: 25),
                        isLoading
                            ? const CircularProgressIndicator()
                            : Container(
                                width: double.infinity,
                                height: 55,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [buttonDeep, primaryPurple]),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: buttonDeep.withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    )
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final success = await context.read<AuthProvider>().verifyOtp(
                                        email, _otpController.text.trim());
                                    if (success && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text("Account Verified Successfully!"),
                                            backgroundColor: Colors.green),
                                      );
                                      Navigator.pushReplacementNamed(context, AppRoutes.login);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30)),
                                  ),
                                  child: const Text(
                                    "VERIFY",
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Didn't receive code? ").fontSize(14),
                            const Text("Resend")
                                .bold()
                                .textColor(buttonDeep)
                                .gestures(onTap: () {
                              // Resend OTP logic
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Reuse wave clippers
class TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 60);
    path.quadraticBezierTo(size.width * 0.25, size.height, size.width * 0.5, size.height - 40);
    path.quadraticBezierTo(size.width * 0.75, size.height - 80, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
