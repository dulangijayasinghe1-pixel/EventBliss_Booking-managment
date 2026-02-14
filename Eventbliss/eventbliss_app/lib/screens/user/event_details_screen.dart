import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../widgets/user_bottom_navbar.dart';
import '../../app_routes.dart'; // Ensure this is imported for AppRoutes constants

class EventDetailsScreen extends StatefulWidget {
  final EventModel event;
  const EventDetailsScreen({super.key, required this.event});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  int _currentIndex = 1; // Defaulting to Explore/Events

  final Color purpleTone = const Color(0xFFA594F9);
  final Color blueTone = const Color(0xFF91DDCF);

  String _formatUrl(String? url) {
    if (url == null || url.isEmpty) {
      return "https://via.placeholder.com/400";
    }
    if (url.startsWith("http")) return url;
    const host = kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
    return "$host$url";
  }

  String _formatDate(DateTime date) {
    return DateFormat('EEE, MMM d, yyyy • hh:mm a').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final liveEvent = context.watch<EventProvider>().allEvents.firstWhere(
          (e) => e.id == widget.event.id,
          orElse: () => widget.event,
        );

    final bool isSoldOut = liveEvent.availableTickets <= 0;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          /// 🔥 IMAGE APP BAR
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _formatUrl(liveEvent.imageUrl),
                    fit: BoxFit.cover,
                  ),
                  Container(
                    color: Colors.black.withOpacity(0.35),
                  ),
                  if (isSoldOut)
                    const Center(
                      child: Text(
                        "SOLD OUT",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          /// 📄 CONTENT
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 120),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          liveEvent.title,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          liveEvent.isFavorited ? Icons.favorite : Icons.favorite_border,
                          color: liveEvent.isFavorited ? Colors.red : Colors.grey,
                          size: 30,
                        ),
                        onPressed: () => context.read<EventProvider>().toggleFavorite(liveEvent.id),
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  _infoRow(Icons.location_on, liveEvent.location),
                  _infoRow(Icons.calendar_today, _formatDate(liveEvent.eventDate)),
                  _infoRow(Icons.payments_outlined, "LKR ${liveEvent.price.toInt()}", isBold: true),
                  _infoRow(
                    Icons.confirmation_number_outlined,
                    "${liveEvent.availableTickets} tickets available",
                    color: isSoldOut ? Colors.red : Colors.green,
                    isBold: true,
                  ),
                  const SizedBox(height: 25),
                  const Text("About Event", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    liveEvent.description,
                    style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      /// 🎟 BOOK BUTTON (Now leads to Checkout/Booking Screen)
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: SizedBox(
        width: MediaQuery.of(context).size.width - 40,
        height: 60,
        child: ElevatedButton(
          onPressed: isSoldOut
              ? null
              : () {
                  // UPDATED: Points to checkout route which now returns BookingScreen
                  Navigator.pushNamed(
                    context,
                    AppRoutes.booking, 
                    arguments: {'event': liveEvent},
                  );
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: isSoldOut ? Colors.grey : null,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            padding: EdgeInsets.zero,
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: isSoldOut ? null : LinearGradient(colors: [purpleTone, blueTone]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                isSoldOut ? "Registration Closed" : "Book Now",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ),
      ),

      /// 🔽 BOTTOM NAV (Corrected Route names)
      bottomNavigationBar: UserBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) {
            Navigator.pushNamed(context, AppRoutes.userDashboard);
          } else if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.allEvents);
          } else if (index == 2) {
            // FIXED: Now points to the Payment History screen route
            Navigator.pushNamed(context, AppRoutes.paymentHistory);
          }
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color color = Colors.black87, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}