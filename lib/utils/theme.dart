// lib/utils/theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Thai-inspired vibrant palette
  static const Color primary = Color(0xFFE91E8C); // Hot pink
  static const Color primaryDark = Color(0xFFC2185B);
  static const Color secondary = Color(0xFF7C4DFF); // Purple
  static const Color accent = Color(0xFFFFD700); // Gold
  static const Color accentOrange = Color(0xFFFF6B35);

  static const Color bgDark = Color(0xFF0D0D1A);
  static const Color bgCard = Color(0xFF1A1A2E);
  static const Color bgCardLight = Color(0xFF16213E);
  static const Color textPrimary = Color(0xFFF8F8FF);
  static const Color textSecondary = Color(0xFFB0B0CC);

  static const Color fanCasual = Color(0xFF64B5F6);
  static const Color fanHardcore = Color(0xFFFF80AB);
  static const Color fanFC = Color(0xFFFFD54F);

  static const LinearGradient mainGradient = LinearGradient(
    colors: [Color(0xFFE91E8C), Color(0xFF7C4DFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgDark,
        primaryColor: primary,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: secondary,
          surface: bgCard,
        ),
        textTheme: GoogleFonts.notoSansThaiTextTheme(
          GoogleFonts.poppinsTextTheme(
            ThemeData.dark().textTheme.copyWith(
              titleLarge: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
          ),
        ),
      );

  static TextStyle get displayStyle => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        letterSpacing: -0.5,
      );

  static TextStyle get headingStyle => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      );

  static TextStyle get bodyStyle => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textSecondary,
      );

  static TextStyle get labelStyle => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textSecondary,
        letterSpacing: 0.5,
      );
}

// Gradient text widget
class GradientText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Gradient gradient;

  const GradientText(
    this.text, {
    super.key,
    this.style,
    this.gradient = AppTheme.mainGradient,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(text, style: style),
    );
  }
}
