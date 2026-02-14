import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../app_routes.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  // 🌈 Signature Colors (Purple to Blue)
  final Color gradientStart = const Color(0xFF9575CD); 
  final Color gradientEnd = const Color(0xFF5C7AEA);   

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    
    _controller.forward();
    _handleStartUp();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleStartUp() async {
    // Branding delay
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    final isLoggedIn = await auth.checkLoginStatus();

    if (isLoggedIn) {
      if (auth.userRole.toUpperCase() == 'ADMIN') {
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.userDashboard);
      }
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.guestHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStart, gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🧊 Glassmorphism Container with Event Icon
              ClipRRect(
                borderRadius: BorderRadius.circular(35),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(35),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3), 
                        width: 1.5
                      ),
                    ),
                    child: const Icon(
                      Icons.event_available_rounded, 
                      size: 85, 
                      color: Colors.white,
                    ),
                  ),
                ),
              ).padding(bottom: 30),

              // ✨ Branding with Fixed Shadow Extension
              const Text("EventBliss")
                  .bold()
                  .fontSize(45)
                  .letterSpacing(5)
                  .textColor(Colors.white)
                  .textShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),

              const Text("PLAN • BOOK • ENJOY")
                  .fontSize(12)
                  .bold()
                  .letterSpacing(4)
                  .textColor(Colors.white.withOpacity(0.7))
                  .padding(top: 10),
                  
              const SizedBox(height: 80),
              
              // Minimalist loading bar
              SizedBox(
                width: 40,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.white.withOpacity(0.6),
                  ),
                ).clipRRect(all: 10),
              ),
            ],
          ).alignment(Alignment.center),
        ),
      ),
    );
  }
}