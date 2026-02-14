import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/my_widgets.dart';
import '../../widgets/user_bottom_navbar.dart'; // import the navbar

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  int _currentIndex = 2; // My Tickets / Payment tab index

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<BookingProvider>().fetchUserBookings());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Tickets"),
        backgroundColor: const Color(0xFF9575CD),
      ),
      body: provider.isLoading
          ? loadingWidget(message: "Loading your tickets...")
          : provider.userBookings.isEmpty
              ? const Text("No bookings found.").center()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: provider.userBookings.length,
                  itemBuilder: (context, index) {
                    return bookingCardWidget(provider.userBookings[index]);
                  },
                ),
      bottomNavigationBar: UserBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: (index) {
          setState(() {
            _currentIndex = index;
          });

          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/user_dashboard');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/all_events');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/my_bookings');
          }
        },
      ),
    );
  }
}
