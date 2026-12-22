import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Builds the app's [ThemeData] from [AppColors] and [AppSpacing].
///
/// Widgets should pull styling from `Theme.of(context)` wherever possible so
/// there are no inline colours or ad-hoc text styles scattered through the UI.
abstract final class AppTheme {
  const AppTheme._();

  /// The app's whole font pairing lives here — change these two Google
  /// Fonts family names to change every headline/number (display) or every
  /// other piece of text (body) across the app in one place.
  static const _displayFontFamily = 'Varela Round';
  static const _bodyFontFamily = 'Mulish';

  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      secondary: AppColors.accentDeep,
      onSecondary: AppColors.onAccent,
      surface: AppColors.card,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _textTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: _display(
          color: AppColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onAccent,
          disabledBackgroundColor: AppColors.accentSoft,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          textStyle: _body(fontSize: 17, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showUnselectedLabels: true,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.card,
        selectedColor: AppColors.accent,
        side: const BorderSide(color: AppColors.divider),
        labelStyle: _body(color: AppColors.textPrimary),
        secondaryLabelStyle: _body(color: AppColors.onAccent),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
        ),
      ),
    );
  }

  /// The display font (headlines, big numbers) merged over [textStyle].
  static TextStyle _display({
    TextStyle? textStyle,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
  }) => GoogleFonts.getFont(
    _displayFontFamily,
    textStyle: textStyle,
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
  );

  /// The body font (everything else) merged over [textStyle].
  static TextStyle _body({
    TextStyle? textStyle,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
  }) => GoogleFonts.getFont(
    _bodyFontFamily,
    textStyle: textStyle,
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
  );

  static TextTheme _textTheme(TextTheme base) {
    final bodyTheme = GoogleFonts.getTextTheme(_bodyFontFamily, base);
    return bodyTheme.copyWith(
      headlineLarge: _display(
        textStyle: bodyTheme.headlineLarge,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: _display(
        textStyle: bodyTheme.headlineMedium,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: bodyTheme.titleMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: bodyTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
      // Muted, spaced-out label used for the small ALL-CAPS captions.
      labelSmall: bodyTheme.labelSmall?.copyWith(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }
}
