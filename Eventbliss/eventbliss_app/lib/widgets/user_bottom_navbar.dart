import 'package:flutter/material.dart';

class UserBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabChanged;

  // Colors
  final Color purpleTone = const Color(0xFFA594F9);
  final Color blueTone = const Color(0xFF91DDCF);

  const UserBottomNavBar({super.key, required this.currentIndex, required this.onTabChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [purpleTone, blueTone]),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navIcon(0, Icons.home_rounded, "Home"),
            _navIcon(1, Icons.explore_rounded, "Explore"),
            _navIcon(2, Icons.confirmation_number_rounded, "Bookings"), // Changed here
          ],
        ),
      ),
    );
  }

  Widget _navIcon(int index, IconData icon, String label) {
    bool isActive = currentIndex == index;
    return GestureDetector(
      onTap: () => onTabChanged(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? Colors.white : Colors.white60),
          Text(label, style: TextStyle(
            fontSize: 12, 
            color: isActive ? Colors.white : Colors.white60,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          )),
        ],
      ),
    );
  }
}
