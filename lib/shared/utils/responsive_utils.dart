import 'package:flutter/material.dart';

class ResponsiveUtils {
  // Breakpoints for different screen sizes
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // Samsung Galaxy A21s specific dimensions
  static const double samsungA21sWidth = 720;
  static const double samsungA21sHeight = 1600;
  static const double samsungA21sAspectRatio = 20 / 9;

  // Screen type detection
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= tabletBreakpoint;
  }

  static bool isSamsungA21s(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return (size.width - samsungA21sWidth).abs() < 50 &&
        (size.height - samsungA21sHeight).abs() < 50;
  }

  // Responsive sizing
  static double getResponsiveWidth(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }

  static double getResponsiveHeight(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }

  static double getResponsiveFontSize(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }

  static double getResponsivePadding(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }

  // Grid responsive columns
  static int getGridColumns(
    BuildContext context, {
    int mobileColumns = 2,
    int tabletColumns = 3,
    int desktopColumns = 4,
  }) {
    if (isDesktop(context)) return desktopColumns;
    if (isTablet(context)) return tabletColumns;
    return mobileColumns;
  }

  // Responsive aspect ratio
  static double getResponsiveAspectRatio(
    BuildContext context, {
    required double mobile,
    double? tablet,
    double? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }

  // Samsung A21s specific optimizations
  static double getSamsungOptimizedSize(
    BuildContext context, {
    required double baseSize,
    double scaleFactor = 1.0,
  }) {
    if (isSamsungA21s(context)) {
      // Optimize for 720px width
      return baseSize * scaleFactor * (samsungA21sWidth / 400);
    }
    return baseSize * scaleFactor;
  }

  // Responsive text scaling
  static double getTextScaleFactor(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 400) return 0.9;
    if (screenWidth < 600) return 1.0;
    if (screenWidth < 900) return 1.1;
    return 1.2;
  }

  // Responsive spacing
  static EdgeInsets getResponsiveEdgeInsets(
    BuildContext context, {
    required EdgeInsets mobile,
    EdgeInsets? tablet,
    EdgeInsets? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }

  // Container responsive sizing
  static BoxConstraints getResponsiveConstraints(
    BuildContext context, {
    required BoxConstraints mobile,
    BoxConstraints? tablet,
    BoxConstraints? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }
}
