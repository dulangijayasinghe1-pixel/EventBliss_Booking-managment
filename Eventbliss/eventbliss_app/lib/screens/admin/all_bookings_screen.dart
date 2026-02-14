import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/booking_provider.dart';

class AllBookingsScreen extends StatefulWidget {
  const AllBookingsScreen({super.key});

  @override
  State<AllBookingsScreen> createState() => _AllBookingsScreenState();
}

class _AllBookingsScreenState extends State<AllBookingsScreen> {
  // 🌈 Modern Glass Palette
  final Color primaryPurple = const Color(0xFF9575CD);
  final Color lightBlue = const Color(0xFF81D4FA);
  final Color accentDark = const Color(0xFF5E35B1);
  final Color glassWhite = Colors.white.withOpacity(0.9);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<BookingProvider>().fetchAllBookings());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE), // Ultra light grey/blue background
      appBar: AppBar(
        leading: const BackButton(color: Color(0xFF5E35B1)),
        title: const Text("Global Bookings")
            .bold()
            .fontSize(22)
            .textColor(const Color(0xFF5E35B1)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          Icon(Icons.history_edu_rounded, color: accentDark).padding(right: 20),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          
          // 📊 Minimalist Summary Section
          _buildSummaryRow(provider.userBookings.length).padding(horizontal: 20),

          const SizedBox(height: 15),

          Expanded(
            child: provider.isLoading
                ? const CircularProgressIndicator().center()
                : provider.userBookings.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        itemCount: provider.userBookings.length,
                        itemBuilder: (context, index) {
                          final booking = provider.userBookings[index];
                          return _bookingCard(booking);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(int count) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem("Total Orders", count.toString(), Icons.shopping_bag_outlined),
          Container(width: 1, height: 30, color: Colors.grey.shade200),
          _statItem("System Status", "Live", Icons.cloud_done_outlined),
        ],
      ),
    );
  }

  Widget _statItem(String title, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: lightBlue),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title).fontSize(11).textColor(Colors.grey),
            Text(value).bold().fontSize(15).textColor(accentDark),
          ],
        ),
      ],
    );
  }

  Widget _bookingCard(dynamic booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // 🎨 GRADIENT: Light Blue Mix Light Purple
        gradient: LinearGradient(
          colors: [
            lightBlue.withOpacity(0.15), 
            primaryPurple.withOpacity(0.15)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        // 🧊 GLASS EFFECT: White border and slight blur simulation
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Frosted Icon Container
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: primaryPurple.withOpacity(0.1), blurRadius: 10)
              ]
            ),
            child: Icon(Icons.confirmation_num_rounded, color: accentDark, size: 24),
          ),
          const SizedBox(width: 18),
          
          // Details Column
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(booking.eventTitle)
                  .bold()
                  .fontSize(16)
                  .textColor(accentDark)
                  .padding(bottom: 4),
              
              Text("Transaction ID: #BK-${booking.id ?? '7712'}")
                  .fontSize(11)
                  .textColor(Colors.grey.shade600),
              
              const SizedBox(height: 10),
              
              Row(
                children: [
                  _ticketBadge(booking.ticketCount),
                  const SizedBox(width: 12),
                  Text("LKR ${booking.totalPrice.toInt()}")
                      .bold()
                      .fontSize(15)
                      .textColor(const Color(0xFF2E7D32)),
                ],
              ),
            ],
          ).expanded(),

          // Minimalist Status Indicator
          Column(
            children: [
              const Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 20),
              const SizedBox(height: 4),
              const Text("PAID")
                  .bold()
                  .fontSize(9)
                  .textColor(const Color(0xFF4CAF50)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ticketBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accentDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text("× $count")
          .bold()
          .fontSize(11)
          .textColor(Colors.white),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.receipt_long_rounded, size: 70, color: lightBlue.withOpacity(0.3)),
        const SizedBox(height: 20),
        const Text("No booking records found")
            .fontSize(16)
            .textColor(Colors.grey.shade400),
      ],
    ).center();
  }
}