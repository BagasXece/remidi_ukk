import 'package:flutter/material.dart';

class RoleBasedWidget extends StatelessWidget {
  final String role;
  final Widget child;

  const RoleBasedWidget({super.key, required this.role, required this.child});

  @override
  Widget build(BuildContext context) {
    // TODO: Implement role checking
    return child;
  }
}
