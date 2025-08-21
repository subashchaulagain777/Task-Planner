import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Performance configuration and monitoring utilities
class PerformanceConfig {
  static const bool _enablePerformanceOverlay =
      false; // Set to true in debug mode if needed

  /// Initialize performance optimizations
  static void initialize() {
    // Set preferred orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Enable system UI overlays
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );

    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
  }

  /// Get performance overlay widget (useful for debugging)
  static Widget? getPerformanceOverlay() {
    if (_enablePerformanceOverlay) {
      return const PerformanceOverlay();
    }
    return null;
  }

  /// Check if running in debug mode
  static bool get isDebugMode {
    return kDebugMode;
  }

  /// Performance tips for developers
  static List<String> get performanceTips => [
    'Use const constructors for static widgets',
    'Avoid heavy operations in build() method',
    'Use AnimatedBuilder instead of setState for animations',
    'Implement proper dispose() methods',
    'Use RepaintBoundary for complex widgets',
    'Avoid unnecessary widget rebuilds',
    'Profile your app with Flutter Inspector',
  ];
}
