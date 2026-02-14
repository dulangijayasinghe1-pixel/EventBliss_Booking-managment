import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';


Widget paymentMethodWidget(String title, IconData icon, bool isSelected, VoidCallback onTap) =>
  [
    Icon(icon, color: isSelected ? Colors.blue : Colors.grey),
    Text(title).padding(left: 15).expanded(),
    if (isSelected) const Icon(Icons.check_circle, color: Colors.blue),
  ]
  .toRow()
  .padding(all: 20)
  .decorated(
    color: isSelected ? Colors.blue.withOpacity(0.05) : Colors.transparent,
    borderRadius: BorderRadius.circular(15),
    border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
  )
  .gestures(onTap: onTap)
  .padding(vertical: 8);