import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';

Widget loadingWidget({String? message}) => 
  Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const CircularProgressIndicator(color: Colors.blueAccent),
      if (message != null) 
        Text(message)
          .fontSize(16)      // 1. Set font size FIRST
          .opacity(0.8)      // 2. Set opacity
          .padding(top: 15), // 3. Finally, add padding
    ],
  ).center();