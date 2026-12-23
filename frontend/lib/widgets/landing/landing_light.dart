import 'package:flutter/material.dart';

/// Light surfaces shared by the landing page and workspace.
abstract final class LandingLight {
  static const hero = [
    Color(0xFFFCFFFA),
    Color(0xFFF0FBEF),
    Color(0xFFCBEFD8),
  ];
  static const about = [
    Color(0xFFFFFFFF),
    Color(0xFFF8FCF8),
    Color(0xFFEDF8F0),
  ];
  static const steps = [
    Color(0xFFE7F7EC),
    Color(0xFFF5FCF6),
    Color(0xFFE4F5E8),
  ];
  static const panel = [Colors.white, Color(0xFFFCFFFD)];
  static const hoverPanel = [Colors.white, Color(0xFFF0FCF3)];
  static const border = Color(0xFFD4E6DA);
  static const iconFill = Color(0xFFD9F5E2);
  static const shadow = [
    BoxShadow(
      color: Color(0x12124D30),
      blurRadius: 24,
      offset: Offset(0, 7),
    ),
  ];
}
