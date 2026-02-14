import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
Widget searchBarWidget({required Function(String) onChanged}) => 
  TextField(
    onChanged: onChanged,
    decoration: const InputDecoration(
      hintText: 'Search for events...',
      prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
      border: InputBorder.none,
    ),
  )
  .padding(horizontal: 15, vertical: 5)
  .decorated(
    color: Colors.grey[100], 
    borderRadius: BorderRadius.circular(15),
    border: Border.all(color: Colors.grey.shade300)
  )
  .padding(all: 15);