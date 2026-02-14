import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/event_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/payment_provider.dart';
import 'package:styled_widget/styled_widget.dart';

class BookingScreen extends StatefulWidget {
  final EventModel event;
  const BookingScreen({super.key, required this.event});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _ticketCount = 1;

  Future<void> _handleBooking() async {
    final bookingProvider = context.read<BookingProvider>();
    final paymentProvider = context.read<PaymentProvider>();

    final bookingId =
        await bookingProvider.placeBooking(widget.event.id, _ticketCount);

    if (!mounted) return;

    if (bookingId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("❌ Booking failed")));
      return;
    }

    final paid = await paymentProvider.confirmPayment(bookingId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(paid
              ? "✅ Payment Successful"
              : "❌ Payment failed")),
    );

    if (paid) Navigator.pushReplacementNamed(context, '/my_bookings');
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<BookingProvider>().isLoading ||
        context.watch<PaymentProvider>().isLoading;

    final total = widget.event.price * _ticketCount;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Checkout").textColor(Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF8E9EFF), Color(0xFF9628FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.event.title)
                          .bold()
                          .fontSize(24)
                          .textColor(Colors.white),
                      Text(widget.event.location)
                          .textColor(Colors.white70)
                          .padding(bottom: 20),
                      const Divider(color: Colors.white24),
                      _row(
                        "Tickets",
                        [
                          IconButton(
                              onPressed: _ticketCount > 1
                                  ? () => setState(() => _ticketCount--)
                                  : null,
                              icon: const Icon(Icons.remove,
                                  color: Colors.white)),
                          Text("$_ticketCount")
                              .bold()
                              .fontSize(20)
                              .textColor(Colors.white),
                          IconButton(
                              onPressed: () => setState(() => _ticketCount++),
                              icon: const Icon(Icons.add, color: Colors.white))
                        ].toRow(),
                      ),
                      _row(
                        "Total",
                        Text("LKR ${total.toStringAsFixed(2)}")
                            .bold()
                            .fontSize(22)
                            .textColor(Colors.white),
                      )
                    ],
                  ),
                ),
                const Spacer(),
                isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : _glassButton(label: "Confirm & Pay", onTap: _handleBooking),
              ],
            ).padding(all: 20),
          ),
        ],
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white24),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _glassButton({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white30),
            ),
            child: Text(label).bold().fontSize(18).textColor(Colors.white),
          ),
        ),
      ),
    ).width(double.infinity);
  }

  Widget _row(String label, Widget trailing) {
    return [
      Text(label).textColor(Colors.white70),
      trailing,
    ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
        .padding(vertical: 12);
  }
}
