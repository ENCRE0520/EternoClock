import 'package:flutter/foundation.dart';

enum FocusStatus { idle, running, paused, completed }

/// Immutable focus mode state model
@immutable
class FocusState {
  final FocusStatus status;
  final int remainingSeconds;
  final int initialDurationSeconds;

  const FocusState({
    this.status = FocusStatus.idle,
    this.remainingSeconds = 25 * 60, // Default 25 min
    this.initialDurationSeconds = 25 * 60,
  });

  double get progress => remainingSeconds / initialDurationSeconds;

  FocusState copyWith({
    FocusStatus? status,
    int? remainingSeconds,
    int? initialDurationSeconds,
  }) {
    return FocusState(
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      initialDurationSeconds:
          initialDurationSeconds ?? this.initialDurationSeconds,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FocusState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          remainingSeconds == other.remainingSeconds &&
          initialDurationSeconds == other.initialDurationSeconds;

  @override
  int get hashCode =>
      Object.hash(status, remainingSeconds, initialDurationSeconds);
}
