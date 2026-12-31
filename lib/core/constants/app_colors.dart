import 'package:material_ui/material_ui.dart';

class AppColors {
  /// The accent. To recolour the app, change these two and [sidebarSelected].
  static const Color primary = Color(0xFF0A66D6);
  static const Color primarySoft = Color(0xFFE3EEFC);

  // Sidebar
  static const Color sidebar = Color(0xFFEFEEF1);
  static const Color sidebarSelected = Color(0xFFCAD9EE);

  /// Sidebar and settings icons.
  static const Color indigo = Color(0xFF5E5CE6);
  static const Color orange = Color(0xFFD9730D);
  static const Color red = Color(0xFFD0392E);
  static const Color green = Color(0xFF1F8A4C);
  static const Color grey = Color(0xFF7C7C82);

  // Surfaces
  static const Color background = Color(0xFFF6F6F7);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFFAFAFB);
  static const Color rowAlternate = Color(0xFFF7F7F9);
  static const Color hover = Color(0xFFEDEDF0);
  static const Color segmentTrack = Color(0xFFE6E6EA);
  static const Color border = Color(0xFFE3E3E6);
  static const Color inputBorder = Color(0xFFD2D2D7);

  // Text
  static const Color text = Color(0xFF1D1D1F);
  static const Color textMuted = Color(0xFF6A6A6F);
  static const Color hintColor = Color(0xFF6E6E73);

  // Status. Also used as text, so dark enough to read on white.
  static const Color success = Color(0xFF1B7F45);
  static const Color warning = Color(0xFFA86200);
  static const Color danger = Color(0xFFC9362B);
  static const Color info = Color(0xFF3567B8);
  static const Color neutral = Color(0xFF6E6E73);
}
