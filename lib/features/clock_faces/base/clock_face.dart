import 'package:flutter/material.dart';

/// Abstract base class for all clock face implementations.
/// 
/// To add a new clock face:
/// 1. Create a new folder under `lib/features/clock_faces/`
/// 2. Create a class extending `ClockFace`
/// 3. Implement all required getters and `buildClock()` method
/// 4. Register in `ClockFaceRegistry`
abstract class ClockFace extends StatelessWidget {
  const ClockFace({super.key});

  /// Unique identifier for this clock face
  String get id;

  /// Display name shown in the theme picker
  String get displayName;

  /// Asset path for preview thumbnail
  String get thumbnailAsset;

  /// Brief description of the clock style
  String get description;

  /// Build the clock widget with the given time
  Widget buildClock(BuildContext context, DateTime time);

  @override
  Widget build(BuildContext context) {
    // Default implementation - subclasses should use buildClock with current time
    return buildClock(context, DateTime.now());
  }
}

/// Metadata about a clock face for display in settings
class ClockFaceInfo {
  final String id;
  final String displayName;
  final String thumbnailAsset;
  final String description;
  final ClockFace Function() factory;

  const ClockFaceInfo({
    required this.id,
    required this.displayName,
    required this.thumbnailAsset,
    required this.description,
    required this.factory,
  });
}
