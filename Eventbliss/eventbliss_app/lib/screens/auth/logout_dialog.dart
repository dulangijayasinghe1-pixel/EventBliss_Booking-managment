import 'package:flutter/material.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

void showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Logout").bold(),
      content: const Text("Are you sure you want to exit?"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () {
            context.read<AuthProvider>().logout();
            Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
          }, 
          child: const Text("Logout").textColor(Colors.white)
        ),
      ],
    ),
  );
}