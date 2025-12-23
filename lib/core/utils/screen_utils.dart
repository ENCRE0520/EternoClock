import 'package:flutter/widgets.dart';

/// Screen utility functions
class ScreenUtils {
  ScreenUtils._();

  /// Get screen size
  static Size screenSize(BuildContext context) {
    return MediaQuery.sizeOf(context);
  }

  /// Get screen width
  static double screenWidth(BuildContext context) {
    return MediaQuery.sizeOf(context).width;
  }

  /// Get screen height
  static double screenHeight(BuildContext context) {
    return MediaQuery.sizeOf(context).height;
  }

  /// Check if landscape orientation
  static bool isLandscape(BuildContext context) {
    return MediaQuery.orientationOf(context) == Orientation.landscape;
  }

  /// Get safe area padding
  static EdgeInsets safeArea(BuildContext context) {
    return MediaQuery.paddingOf(context);
  }

  /// Calculate responsive font size based on screen
  static double responsiveFontSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final scaleFactor = screenWidth / 375; // Base on iPhone SE width
    return baseSize * scaleFactor.clamp(0.8, 1.5);
  }
}
