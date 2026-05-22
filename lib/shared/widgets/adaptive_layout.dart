import 'package:flutter/material.dart';

class AdaptiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget tablet;

  const AdaptiveLayout({super.key, required this.mobile, required this.tablet});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 720) {
      return tablet;
    }
    return mobile;
  }
}
