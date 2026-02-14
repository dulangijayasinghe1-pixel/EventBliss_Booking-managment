import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/event_provider.dart';

class GuestHomeScreen extends StatefulWidget {
  const GuestHomeScreen({super.key});

  @override
  State<GuestHomeScreen> createState() => _GuestHomeScreenState();
}

class _GuestHomeScreenState extends State<GuestHomeScreen> {
  // 🌈 Brand Palette
  final Color purpleTone = const Color(0xFFB39DDB);
  final Color blueTone = const Color(0xFF82B1FF);
  final Color bgColor = Colors.white;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<EventProvider>().fetchAllEvents());
  }

  String _formatUrl(String? url) {
    if (url == null || url.isEmpty) return "";
    if (url.startsWith("http")) return url;
    const String host = kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
    return "$host$url";
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // 🌊 Taller Top Wave
          CustomPaint(
            size: Size(size.width, 300), // ✅ taller wave
            painter: WavePainter(purpleTone, blueTone),
          ),

          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTransparentAppBar(),
                _buildHeroContent(),

                const SizedBox(height: 20),

                // 🔍 Glass Search Bar
                _buildGlassSearchBar(),

                const SizedBox(height: 40),

                // 📌 Upcoming Events Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Upcoming Events")
                          .bold()
                          .fontSize(24)
                          .textColor(const Color(0xFF2D3436)),
                      const SizedBox(height: 4),
                      const Text("Handpicked experiences for you")
                          .fontSize(14)
                          .textColor(Colors.grey),
                      const SizedBox(height: 20),
                      eventProvider.isLoading
                          ? const CircularProgressIndicator().center().padding(top: 50)
                          : _buildEventList(eventProvider),
                    ],
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassSearchBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [
                    purpleTone.withOpacity(0.3),
                    blueTone.withOpacity(0.3),
                  ],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: const TextField(
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search for events...",
                  hintStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.search, color: Colors.white),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildTransparentAppBar() => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("EventBliss")
                  .bold()
                  .fontSize(22)
                  .textColor(Colors.white),
              _buildGlassLoginButton(),
            ],
          ),
        ),
      );

  Widget _buildGlassLoginButton() => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  purpleTone.withOpacity(0.3),
                  blueTone.withOpacity(0.3),
                ],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.login_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                const Text("Login").bold().textColor(Colors.white),
              ],
            ),
          ).gestures(onTap: () => Navigator.pushNamed(context, '/login')),
        ),
      );

  Widget _buildHeroContent() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 40),
            Text(
              "Discover\nAmazing Events",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.0,
              ),
            ),
          ],
        ),
      );

  Widget _buildEventList(EventProvider provider) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: provider.allEvents.length,
      itemBuilder: (context, index) {
        final event = provider.allEvents[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  colors: [
                    purpleTone.withOpacity(0.15),
                    blueTone.withOpacity(0.15),
                  ],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Image.network(
                    _formatUrl(event.imageUrl),
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ).clipRRect(all: 20),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(event.title)
                          .bold()
                          .fontSize(18)
                          .textColor(const Color(0xFF2D3436)),
                      Text(event.location)
                          .fontSize(12)
                          .textColor(Colors.grey[600]!),
                      const SizedBox(height: 8),
                      Text("LKR ${event.price.toInt()}")
                          .bold()
                          .textColor(blueTone),
                    ],
                  ).expanded(),
                ],
              ).height(100),
            ),
          ),
        ).gestures(onTap: () {});
      },
    );
  }
}

// 🌊 Taller Wave Painter
class WavePainter extends CustomPainter {
  final Color startColor;
  final Color endColor;
  WavePainter(this.startColor, this.endColor);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..shader = LinearGradient(
        colors: [startColor, endColor],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    Path path = Path();
    path.lineTo(0, size.height * 0.75); // ✅ taller wave

    // 🌊 Smooth Bezier curves
    var firstCP = Offset(size.width * 0.25, size.height * 1.1);
    var firstEP = Offset(size.width * 0.5, size.height * 0.75);
    path.quadraticBezierTo(firstCP.dx, firstCP.dy, firstEP.dx, firstEP.dy);

    var secondCP = Offset(size.width * 0.75, size.height * 0.55);
    var secondEP = Offset(size.width, size.height * 0.8);
    path.quadraticBezierTo(secondCP.dx, secondCP.dy, secondEP.dx, secondEP.dy);

    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
