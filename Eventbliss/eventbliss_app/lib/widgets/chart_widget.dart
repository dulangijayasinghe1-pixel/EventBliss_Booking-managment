import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';

Widget chartWidget(String label, double progress) {
  // progress should be between 0.0 and 1.0 (e.g., 0.7 for 70%)
  final percentage = (progress * 100).toInt();

  return [
    // 1. Label and Percentage Text
    [
      Text(label)
          .fontSize(14)
          .bold(),
      Text('$percentage%')
          .fontSize(14)
          .opacity(0.6),
    ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween),

    const SizedBox(height: 8),

    // 2. The Progress Bar Container
    Stack(
      children: [
        // Background track
        Container()
            .height(12)
            .width(double.infinity)
            .decorated(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
            ),
            
        // The actual progress fill
        FractionallySizedBox(
          widthFactor: progress,
          child: Container()
              .height(12)
              .decorated(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(10),
              ),
        ),
      ],
    ),
  ]
  .toColumn()
  .padding(vertical: 10, horizontal: 20);
}