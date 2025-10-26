// lib/widgets/responsive_layout.dart
import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget web;
  const ResponsiveLayout({Key? key, required this.mobile, required this.web}) : super(key: key);

  static bool isWeb(BuildContext context) => MediaQuery.of(context).size.width > 800;

  @override
  Widget build(BuildContext context) {
    if (isWeb(context)) {
      return web;
    } else {
      return mobile;
    }
  }
}
