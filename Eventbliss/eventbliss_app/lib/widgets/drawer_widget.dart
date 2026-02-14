import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class DrawerWidget extends StatelessWidget {
  const DrawerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to AuthProvider to get user details
    final auth = context.watch<AuthProvider>();
    
    return Drawer(
      child: [
        // 1. Header Section
        [
          const CircleAvatar(
            radius: 40, 
            child: Icon(Icons.person, size: 40),
          ).padding(bottom: 10),
          
          Text(auth.user?.username ?? 'Guest')
              .bold()
              .fontSize(20)
              .textColor(Colors.white), // Correct: Color on Text
              
          Text(auth.user?.role ?? 'GUEST')
              .fontSize(14)
              .textColor(Colors.white70), // Correct: Color on Text
        ]
        .toColumn()
        .alignment(Alignment.centerLeft)
        .padding(all: 20, top: 50)
        .backgroundColor(Colors.blueAccent),

        // 2. Navigation Items
        _drawerItem(
          Icons.home, 
          "Home", 
          () => Navigator.pushNamed(context, '/home'),
        ),
        
        _drawerItem(
          Icons.history, 
          "My Bookings", 
          () => Navigator.pushNamed(context, '/bookings'),
        ),
        
        // Push logout to the bottom
        const Spacer(),
        
        const Divider(),
        
        _drawerItem(
          Icons.logout, 
          "Logout", 
          () => auth.logout(),
          color: Colors.red, // Passing color as parameter
        ),
      ].toColumn(),
    );
  }

  // Helper method to keep UI code "flat" and readable
  Widget _drawerItem(IconData icon, String title, VoidCallback onTap, {Color color = Colors.black87}) =>
      [
        Icon(icon, color: color).padding(right: 15),
        Text(title)
            .fontSize(16)
            .textColor(color) // Apply text color here, NOT on the row
            .bold(),
      ]
      .toRow()
      .padding(all: 20)
      .gestures(onTap: onTap); // Makes the row clickable
}