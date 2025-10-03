import 'package:flutter/material.dart';
import '../../config/app_themes.dart';

class ThemeUtils {
  // Get theme-aware colors
  static Color getPrimaryColor(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  static Color getOnPrimaryColor(BuildContext context) {
    return Theme.of(context).colorScheme.onPrimary;
  }

  static Color getSurfaceColor(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  static Color getOnSurfaceColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).scaffoldBackgroundColor;
  }

  static Color getCardColor(BuildContext context) {
    return Theme.of(context).cardColor;
  }

  static Color getDividerColor(BuildContext context) {
    return Theme.of(context).dividerColor;
  }

  // Get text colors with opacity
  static Color getPrimaryTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  static Color getSecondaryTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
  }

  static Color getTertiaryTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4);
  }

  // Get status colors
  static Color getSuccessColor(BuildContext context) {
    return AppThemes.getSuccessColor(context);
  }

  static Color getWarningColor(BuildContext context) {
    return AppThemes.getWarningColor(context);
  }

  static Color getErrorColor(BuildContext context) {
    return AppThemes.getErrorColor(context);
  }

  static Color getInfoColor(BuildContext context) {
    return AppThemes.getInfoColor(context);
  }

  // Get gradients
  static List<Color> getPrimaryGradient(BuildContext context) {
    return AppThemes.getPrimaryGradient(context);
  }

  static List<Color> getSecondaryGradient(BuildContext context) {
    return AppThemes.getSecondaryGradient(context);
  }

  // Get theme-aware text styles
  static TextStyle getHeadingStyle(BuildContext context, {double? fontSize}) {
    return TextStyle(
      fontSize: fontSize ?? 24,
      fontWeight: FontWeight.bold,
      color: getPrimaryTextColor(context),
    );
  }

  static TextStyle getSubheadingStyle(
    BuildContext context, {
    double? fontSize,
  }) {
    return TextStyle(
      fontSize: fontSize ?? 18,
      fontWeight: FontWeight.w600,
      color: getPrimaryTextColor(context),
    );
  }

  static TextStyle getBodyStyle(BuildContext context, {double? fontSize}) {
    return TextStyle(
      fontSize: fontSize ?? 14,
      color: getPrimaryTextColor(context),
    );
  }

  static TextStyle getCaptionStyle(BuildContext context, {double? fontSize}) {
    return TextStyle(
      fontSize: fontSize ?? 12,
      color: getSecondaryTextColor(context),
    );
  }

  // Get theme-aware button styles
  static ButtonStyle getPrimaryButtonStyle(BuildContext context) {
    return ElevatedButton.styleFrom(
      backgroundColor: getPrimaryColor(context),
      foregroundColor: getOnPrimaryColor(context),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  static ButtonStyle getSecondaryButtonStyle(BuildContext context) {
    return OutlinedButton.styleFrom(
      foregroundColor: getPrimaryColor(context),
      side: BorderSide(color: getPrimaryColor(context)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  static ButtonStyle getTextButtonStyle(BuildContext context) {
    return TextButton.styleFrom(foregroundColor: getPrimaryColor(context));
  }

  // Get theme-aware container decorations
  static BoxDecoration getCardDecoration(BuildContext context) {
    return BoxDecoration(
      color: getCardColor(context),
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  static BoxDecoration getGradientDecoration(BuildContext context) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: getPrimaryGradient(context),
      ),
    );
  }

  // Check if dark mode is active
  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  // Get theme-aware icon colors
  static Color getIconColor(BuildContext context) {
    return getPrimaryTextColor(context);
  }

  static Color getSecondaryIconColor(BuildContext context) {
    return getSecondaryTextColor(context);
  }

  // Get theme-aware input decoration
  static InputDecoration getInputDecoration(
    BuildContext context, {
    String? labelText,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: getSurfaceColor(context),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: getDividerColor(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: getDividerColor(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: getPrimaryColor(context), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: getErrorColor(context)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: getErrorColor(context), width: 2),
      ),
    );
  }
}
