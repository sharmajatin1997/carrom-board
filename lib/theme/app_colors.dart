import 'package:flutter/material.dart';

class AppColors {
  static const Color backgroundDark = Color(0xFF1E110A);
  static const Color panelBackground = Color(0xFF281810);
  static const Color goldLight = Color(0xFFFDE08B);
  static const Color goldMedium = Color(0xFFECA641);
  static const Color goldDark = Color(0xFFB17118);
  static const Color textWhite = Colors.white;
  static const Color textGrey = Color(0xFFAAAAAA);

  static const RadialGradient backgroundGradient = RadialGradient(
    center: Alignment.center,
    radius: 0.8,
    colors: [
      Color(0xFF3A1F10), // Warm brown in the center
      Color(0xFF1E0E05), // Darker edge
      Color(0xFF0F0602), // Almost black at the extreme corners
    ],
    stops: [0.0, 0.6, 1.0],
  );

  // Button Gradients
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFEBB224), Color(0xFFC97C00)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF1F60B8), Color(0xFF113D7A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF3A8934), Color(0xFF1D5A1B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF673AB7), Color(0xFF311B92)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient bronzeGradient = LinearGradient(
    colors: [Color(0xFF863E10), Color(0xFFCC671F)],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );

  static const LinearGradient navButtonGradient = LinearGradient(
    colors: [Color(0xFF3B2416), Color(0xFF4A3121)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
