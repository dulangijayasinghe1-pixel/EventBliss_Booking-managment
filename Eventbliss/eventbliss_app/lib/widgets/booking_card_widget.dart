import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../models/booking_model.dart';
Widget bookingCardWidget(BookingModel booking) => 
  [
    const Icon(Icons.event_available, color: Colors.blue, size: 30)
        .padding(all: 10)
        // FIX: Use BoxShape.circle here
        .decorated(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
    
    [
      Text(booking.eventTitle).bold().fontSize(16),
      Text("Tickets: ${booking.ticketCount} • Total: LKR ${booking.totalPrice}")
          .fontSize(14)
          .opacity(0.7),
    ]
    .toColumn(crossAxisAlignment: CrossAxisAlignment.start)
    .padding(left: 15)
    .expanded(),
    
    const Text("Success")
        .bold()
        .textColor(Colors.green)
        .padding(horizontal: 10, vertical: 5)
        .decorated(
          color: Colors.green.withOpacity(0.1), 
          borderRadius: BorderRadius.circular(10)
        )
  ]
  .toRow()
  .padding(all: 15)
  // card() is a special extension, ensure elevation is a double
  .card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    elevation: 2.0,
  )
  .padding(horizontal: 10, vertical: 5);