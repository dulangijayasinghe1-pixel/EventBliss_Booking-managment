import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:styled_widget/styled_widget.dart';
import '../../providers/auth_provider.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _oldPass = TextEditingController();
  final TextEditingController _newPass = TextEditingController();
  bool _isOldObscure = true;
  bool _isNewObscure = true;

  // Purple → Blue gradient
  final Color gradientStart = const Color(0xFF673AB7); // deep purple
  final Color gradientEnd = const Color(0xFF5C7AEA); // soft blue

  @override
  void dispose() {
    _oldPass.dispose();
    _newPass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Security Settings"),
        elevation: 0,
        backgroundColor: Colors.grey.shade50,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(top: h * 0.05),
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Text
              Text(
                "Update your password to keep your account secure",
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ).padding(bottom: 30),

              // Old Password
              TextField(
                controller: _oldPass,
                obscureText: _isOldObscure,
                decoration: InputDecoration(
                  labelText: "Current Password",
                  prefixIcon: Icon(Icons.lock_outline, color: gradientStart),
                  suffixIcon: IconButton(
                    icon: Icon(_isOldObscure
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () =>
                        setState(() => _isOldObscure = !_isOldObscure),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                ),
              ).padding(bottom: 20),

              // New Password
              TextField(
                controller: _newPass,
                obscureText: _isNewObscure,
                decoration: InputDecoration(
                  labelText: "New Password",
                  prefixIcon: Icon(Icons.lock_outline, color: gradientStart),
                  suffixIcon: IconButton(
                    icon: Icon(_isNewObscure
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () =>
                        setState(() => _isNewObscure = !_isNewObscure),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                ),
              ).padding(bottom: 40),

              // Update Button
              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Container(
                      width: double.infinity,
                      height: 55,
                      decoration: BoxDecoration(
                        gradient:
                            LinearGradient(colors: [gradientStart, gradientEnd]),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: gradientStart.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          )
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          final oldPass = _oldPass.text.trim();
                          final newPass = _newPass.text.trim();

                          if (oldPass.isEmpty || newPass.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text("Please fill all fields")),
                            );
                            return;
                          }

                          final success = await context
                              .read<AuthProvider>()
                              .changePassword(oldPass, newPass);

                          if (context.mounted) {
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Password Updated!")),
                              );
                              Navigator.pop(context);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        "Incorrect current password or connection error")),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text(
                          "Update Password",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
