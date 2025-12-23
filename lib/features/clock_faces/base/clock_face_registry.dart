import 'clock_face.dart';
import '../flip_clock/flip_clock_face.dart';
import '../minimal_digital/minimal_digital_face.dart';
import '../soft_pop/soft_pop_face.dart';

/// Registry of all available clock faces.
///
/// Add new clock faces here by adding a new `ClockFaceInfo` entry.
class ClockFaceRegistry {
  ClockFaceRegistry._();

  /// List of all registered clock faces
  static final List<ClockFaceInfo> faces = [
    ClockFaceInfo(
      id: 'flip_clock',
      displayName: 'Flip Clock',
      thumbnailAsset: 'assets/thumbnails/flip_clock.png',
      description: 'Classic retro flip clock with smooth animations',
      factory: () => const FlipClockFace(),
    ),
    ClockFaceInfo(
      id: 'minimal_digital',
      displayName: 'Minimal Digital',
      thumbnailAsset: 'assets/thumbnails/minimal_digital.png',
      description: 'Clean, minimalist digital display',
      factory: () => const MinimalDigitalFace(),
    ),
    ClockFaceInfo(
      id: 'soft_pop',
      displayName: 'Soft Pop',
      thumbnailAsset: 'assets/thumbnails/soft_pop.png',
      description: 'Massive, colorful, and bubbly digital clock',
      factory: () => const SoftPopFace(),
    ),
  ];

  /// Get clock face by ID
  static ClockFace? getById(String id) {
    try {
      return faces.firstWhere((f) => f.id == id).factory();
    } catch (_) {
      return null;
    }
  }

  /// Get default clock face
  static ClockFace get defaultFace => faces.first.factory();

  /// Get all clock face IDs
  static List<String> get allIds => faces.map((f) => f.id).toList();
}
