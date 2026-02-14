import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/booking_provider.dart';
import '../../models/booking_model.dart';
import '../../widgets/user_bottom_navbar.dart';

/// Helper to format image URLs from backend
String formatUrl(String? url) {
  if (url == null || url.isEmpty) return "https://via.placeholder.com/400";
  if (url.startsWith("http")) return url;
  const host = kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";
  return "$host$url";
}

/// ---------------- PAYMENT HISTORY SCREEN ----------------
class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  late BookingProvider bookingProvider;
  int _currentIndex = 1; // bottom navbar index

  // Theme colors
  final Color purpleTone = const Color(0xFF8E7BFF);
  final Color blueTone = const Color(0xFF6EC6FF);
  final Color bgLight = const Color(0xFFF6F7FB);

  @override
  void initState() {
    super.initState();
    // Fetch bookings safely after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      bookingProvider = context.read<BookingProvider>();
      bookingProvider.fetchUserBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();

    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text("Payment History"),
        backgroundColor: purpleTone,
        centerTitle: true,
      ),
      bottomNavigationBar: UserBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/user_dashboard');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/all-eve');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/my_bookings');
          }
        },
      ),
      body: bookingProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : bookingProvider.userBookings.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        "No payment history found",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  itemCount: bookingProvider.userBookings.length,
                  itemBuilder: (context, index) {
                    final BookingModel booking =
                        bookingProvider.userBookings[index];

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          children: [
                            // Glassmorphism card
                            BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      purpleTone.withOpacity(0.15),
                                      blueTone.withOpacity(0.15),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: Colors.white.withOpacity(0.2)),
                                ),
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Event Image
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.network(
                                            formatUrl(booking.eventImage),
                                            width: 70,
                                            height: 70,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error,
                                                    stackTrace) =>
                                                Container(
                                              width: 70,
                                              height: 70,
                                              color: Colors.grey[300],
                                              child: const Icon(Icons.event,
                                                  color: Colors.grey),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 15),
                                        // Details
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                booking.eventTitle,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    color: Colors.black87),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                  "Tickets: ${booking.ticketCount}",
                                                  style: TextStyle(
                                                      color:
                                                          Colors.grey[700])),
                                              Text(
                                                "LKR ${booking.totalPrice.toStringAsFixed(2)}",
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: purpleTone),
                                              ),
                                              Text(
                                                "Status: ${booking.status}",
                                                style: TextStyle(
                                                    color: booking.status ==
                                                            "CONFIRMED"
                                                        ? Colors.green
                                                        : Colors.orange),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          DateFormat('dd MMM yyyy • hh:mm a')
                                              .format(booking.bookingDate),
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600]),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content: Text(
                                                        "Downloading Receipt...")));
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [purpleTone, blueTone],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: const Text(
                                              "Download Receipt",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
