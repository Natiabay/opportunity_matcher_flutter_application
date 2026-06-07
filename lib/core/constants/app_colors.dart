import 'package:flutter/material.dart';

/// Tsehay-inspired professional dark palette for ScholarPath.
class AppColors {
  AppColors._();

  // Core dark surfaces
  static const Color background = Color(0xFF050A1E);
  static const Color surface = Color(0xFF111836);
  static const Color surfaceElevated = Color(0xFF161D35);
  static const Color surfaceVariant = Color(0xFF1A2240);

  // Brand teal accent (primary CTA)
  static const Color teal = Color(0xFF00F2C3);
  static const Color tealMuted = Color(0xFF00C9A7);
  static const Color tealDark = Color(0xFF050A1E);

  // Legacy aliases mapped to new palette
  static const Color primary = Color(0xFF111836);
  static const Color primaryLight = Color(0xFF1E2A52);
  static const Color primaryDark = Color(0xFF050A1E);
  static const Color primaryContainer = Color(0xFF1A2240);

  static const Color accent = teal;
  static const Color accentLight = Color(0xFF7AFFEC);
  static const Color accentDark = tealDark;

  static const Color secondary = teal;
  static const Color secondaryLight = Color(0xFF1A3A4A);
  static const Color secondaryDark = Color(0xFF00897B);

  static const Color success = Color(0xFF00E676);
  static const Color successLight = Color(0xFF1B3D2F);
  static const Color warning = Color(0xFFFFB74D);
  static const Color warningLight = Color(0xFF3D3020);
  static const Color error = Color(0xFFFF5252);
  static const Color errorLight = Color(0xFF3D1F1F);
  static const Color info = Color(0xFF40C4FF);
  static const Color infoLight = Color(0xFF1A3040);

  static const Color typeScholarship = Color(0xFFCE93D8);
  static const Color typeScholarshipLight = Color(0xFF2A1F35);
  static const Color typeFellowship = teal;
  static const Color typeFellowshipLight = Color(0xFF1A3535);
  static const Color typeInternship = Color(0xFF64B5F6);
  static const Color typeInternshipLight = Color(0xFF1A2840);
  static const Color typeSummerCamp = Color(0xFFFF8A65);
  static const Color typeSummerCampLight = Color(0xFF352520);
  static const Color typeConference = Color(0xFF81C784);
  static const Color typeConferenceLight = Color(0xFF1F3520);
  static const Color typeResearch = Color(0xFFB39DDB);
  static const Color typeResearchLight = Color(0xFF2A2540);

  static const Color urgentDeadline = Color(0xFFFF5252);
  static const Color soonDeadline = Color(0xFFFFB74D);
  static const Color safeDeadline = Color(0xFF00E676);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8B9BB4);
  static const Color textHint = Color(0xFF5A6A85);
  static const Color divider = Color(0xFF1E2845);
  static const Color border = Color(0xFF252D4A);
  static const Color shadow = Color(0x40000000);

  static const Color ethiopianGreen = Color(0xFF00E676);
  static const Color ethiopianYellow = Color(0xFFFFD54F);
  static const Color ethiopianRed = Color(0xFFFF5252);
}
