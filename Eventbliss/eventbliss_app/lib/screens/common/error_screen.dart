import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../app_routes.dart';

class ErrorScreen extends StatelessWidget {
  final String errorMessage;
  
  const ErrorScreen({
    super.key, 
    this.errorMessage = "Something went wrong. Please try again later."
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: <Widget>[
        const Icon(Icons.error_outline, size: 80, color: Colors.redAccent)
            .padding(bottom: 20),
            
        const Text("Oops!")
            .bold()
            .fontSize(28),
            
        Text(errorMessage, textAlign: TextAlign.center) // FIX: Use standard textAlign here
            .fontSize(16)
            .opacity(0.7)
            .padding(horizontal: 40, top: 10, bottom: 30)
            .alignment(Alignment.center), // Center the widget container
            
        ElevatedButton(
          onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.splash),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text("Try Again", style: TextStyle(color: Colors.white)),
        ),
      ].toColumn(mainAxisAlignment: MainAxisAlignment.center).center(),
    );
  }
}