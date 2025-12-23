import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/clock_state.dart';
import '../../clock_faces/base/clock_face_registry.dart';

/// Clock state notifier - manages time updates and clock face selection
class ClockNotifier extends Notifier<ClockState> {
  Timer? _timer;

  @override
  ClockState build() {
    ref.onDispose(_dispose);
    _startTicking();
    return ClockState(time: DateTime.now());
  }

  /// Start the clock tick timer
  void _startTicking() {
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _tick(),
    );
  }

  /// Update time on each tick
  void _tick() {
    state = state.copyWith(time: DateTime.now());
  }

  /// Change the selected clock face
  void selectClockFace(String clockFaceId) {
    state = state.copyWith(selectedClockFaceId: clockFaceId);
  }

  /// Toggle 24-hour format
  void toggle24HourFormat() {
    state = state.copyWith(is24HourFormat: !state.is24HourFormat);
  }

  /// Switch to next theme in registry (for swipe left gesture)
  void nextTheme() {
    final allIds = ClockFaceRegistry.allIds;
    final currentIndex = allIds.indexOf(state.selectedClockFaceId);
    final nextIndex = (currentIndex + 1) % allIds.length;
    state = state.copyWith(selectedClockFaceId: allIds[nextIndex]);
  }

  /// Switch to previous theme in registry (for swipe right gesture)
  void previousTheme() {
    final allIds = ClockFaceRegistry.allIds;
    final currentIndex = allIds.indexOf(state.selectedClockFaceId);
    final prevIndex = (currentIndex - 1 + allIds.length) % allIds.length;
    state = state.copyWith(selectedClockFaceId: allIds[prevIndex]);
  }

  void _dispose() {
    _timer?.cancel();
  }
}

/// Clock state provider
final clockProvider = NotifierProvider<ClockNotifier, ClockState>(
  ClockNotifier.new,
);

/// Derived provider for current time only (for optimization)
final currentTimeProvider = Provider<DateTime>((ref) {
  return ref.watch(clockProvider).time;
});

/// Derived provider for selected clock face ID
final selectedClockFaceIdProvider = Provider<String>((ref) {
  return ref.watch(clockProvider).selectedClockFaceId;
});
