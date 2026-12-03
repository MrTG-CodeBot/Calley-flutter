import 'package:flutter/material.dart';

/// Official Calley brand logo exported from Figma.
class CalleyLogo extends StatelessWidget {
  const CalleyLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/calley_logo.png',
      width: 228,
      height: 60,
      fit: BoxFit.contain,
    );
  }
}
