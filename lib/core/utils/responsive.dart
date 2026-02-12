import 'package:flutter/material.dart';

/// Responsive Utility Class for Flutter Web
/// Handles all responsive breakpoints and adaptive layouts

class Responsive {
  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;
  static const double largeDesktopBreakpoint = 1920;

  // Device Type Checks
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakpoint;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobileBreakpoint &&
      MediaQuery.of(context).size.width < desktopBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktopBreakpoint;

  static bool isLargeDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= largeDesktopBreakpoint;

  // Screen Width
  static double width(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double height(BuildContext context) =>
      MediaQuery.of(context).size.height;

  // Responsive Value
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    required T desktop,
    T? largeDesktop,
  }) {
    if (isLargeDesktop(context) && largeDesktop != null) {
      return largeDesktop;
    } else if (isDesktop(context)) {
      return desktop;
    } else if (isTablet(context) && tablet != null) {
      return tablet;
    } else {
      return mobile;
    }
  }

  // Responsive Widget Builder
  static Widget builder({
    required BuildContext context,
    required Widget mobile,
    Widget? tablet,
    required Widget desktop,
    Widget? largeDesktop,
  }) {
    if (isLargeDesktop(context) && largeDesktop != null) {
      return largeDesktop;
    } else if (isDesktop(context)) {
      return desktop;
    } else if (isTablet(context) && tablet != null) {
      return tablet;
    } else {
      return mobile;
    }
  }

  // Padding & Spacing
  static double get mobilePadding => 16.0;
  static double get tabletPadding => 24.0;
  static double get desktopPadding => 32.0;

  static double getPadding(BuildContext context) {
    return value(
      context,
      mobile: mobilePadding,
      tablet: tabletPadding,
      desktop: desktopPadding,
    );
  }

  // Content Max Width
  static double get contentMaxWidth => 1200.0;
  static double get largeContentMaxWidth => 1400.0;

  // Grid Columns
  static int getGridColumns(BuildContext context) {
    return value(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 3,
      largeDesktop: 4,
    );
  }

  // Sidebar Width
  static double get sidebarWidth => 280.0;
  static double get collapsedSidebarWidth => 80.0;

  // Navbar Height
  static double get navbarHeight => 70.0;
  static double get mobileNavbarHeight => 60.0;

  static double getNavbarHeight(BuildContext context) {
    return isMobile(context) ? mobileNavbarHeight : navbarHeight;
  }

  // Typography Scaling
  static double getHeadlineSize(BuildContext context) {
    return value(
      context,
      mobile: 24.0,
      tablet: 32.0,
      desktop: 40.0,
      largeDesktop: 48.0,
    );
  }

  static double getBodySize(BuildContext context) {
    return value(
      context,
      mobile: 14.0,
      tablet: 15.0,
      desktop: 16.0,
    );
  }
}

/// Responsive Extension on BuildContext
extension ResponsiveExtension on BuildContext {
  bool get isMobile => Responsive.isMobile(this);
  bool get isTablet => Responsive.isTablet(this);
  bool get isDesktop => Responsive.isDesktop(this);
  bool get isLargeDesktop => Responsive.isLargeDesktop(this);

  double get screenWidth => Responsive.width(this);
  double get screenHeight => Responsive.height(this);

  double get padding => Responsive.getPadding(this);
  double get navbarHeight => Responsive.getNavbarHeight(this);
}
