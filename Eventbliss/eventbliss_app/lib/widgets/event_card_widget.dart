import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart'; // Essential for .padding(), .bold()
import '../../models/event_model.dart';           // To access Event properties

Widget eventCardWidget(EventModel event, VoidCallback onTap) => 
  Column(
    children: [
      // Image with fallback for null imageUrl
      Image.network(
        event.imageUrl ?? 'https://via.placeholder.com/300x150?text=Event+Bliss', 
        height: 150, 
        width: double.infinity, 
        fit: BoxFit.cover
      ).clipRRect(all: 15),
      
      Text(event.title)
          .bold()
          .fontSize(18)
          .padding(top: 10),
          
      [
        const Icon(Icons.location_on, size: 14, color: Colors.grey),
        Text(event.location).fontSize(12).opacity(0.7).padding(left: 4),
      ].toRow(),

      Text("LKR ${event.price.toStringAsFixed(2)}")
          .textColor(Colors.green)
          .bold()
          .padding(top: 5),
    ],
  )
  .padding(all: 15)
  .gestures(onTap: onTap) // Makes the whole card clickable
  .card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    elevation: 3,
  );