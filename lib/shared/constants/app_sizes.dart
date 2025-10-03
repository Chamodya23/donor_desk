import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';

class AppSizes {
  // Padding and Margins
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // Icon Sizes
  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;
  static const double iconXXL = 80.0;

  // Button Heights
  static const double buttonHeight = 56.0;
  static const double buttonHeightS = 44.0;

  // Card Heights
  static const double cardHeight = 120.0;

  // Logo Size
  static const double logoSize = 120.0;

  // Responsive utilities
  static double getResponsivePadding(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    return ResponsiveUtils.getResponsivePadding(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  static double getResponsiveFontSize(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    return ResponsiveUtils.getResponsiveFontSize(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  static double getResponsiveIconSize(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    return ResponsiveUtils.getResponsiveWidth(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  static int getResponsiveGridColumns(BuildContext context) {
    return ResponsiveUtils.getGridColumns(context);
  }

  static double getResponsiveAspectRatio(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    return ResponsiveUtils.getResponsiveAspectRatio(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  // Samsung A21s specific optimizations
  static double getSamsungOptimizedSize(BuildContext context, double baseSize) {
    return ResponsiveUtils.getSamsungOptimizedSize(context, baseSize: baseSize);
  }
}
