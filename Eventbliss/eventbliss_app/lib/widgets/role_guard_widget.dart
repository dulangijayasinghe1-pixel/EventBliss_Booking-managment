import 'package:flutter/material.dart';
import 'package:provider/provider.dart';       // To listen to Auth state
import '../providers/auth_provider.dart';      // To check user.role

class RoleGuardWidget extends StatelessWidget {
  final List<String> allowedRoles;
  final Widget child;

  const RoleGuardWidget({
    super.key, 
    required this.allowedRoles, 
    required this.child
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    
    // Check if current user role is in the allowed list
    if (user != null && allowedRoles.contains(user.role)) {
      return child;
    }
    
    // Returns nothing if unauthorized
    return const SizedBox.shrink();
  }
}