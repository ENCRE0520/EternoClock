import 'package:flutter/foundation.dart';

/// Immutable clock state model
@immutable
class ClockState {
  final DateTime time;
  final String selectedClockFaceId;
  final bool is24HourFormat;

  const ClockState({
    required this.time,
    this.selectedClockFaceId = 'flip_clock',
    this.is24HourFormat = true,
  });

  ClockState copyWith({
    DateTime? time,
    String? selectedClockFaceId,
    bool? is24HourFormat,
  }) {
    return ClockState(
      time: time ?? this.time,
      selectedClockFaceId: selectedClockFaceId ?? this.selectedClockFaceId,
      is24HourFormat: is24HourFormat ?? this.is24HourFormat,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClockState &&
          runtimeType == other.runtimeType &&
          time.second == other.time.second &&
          time.minute == other.time.minute &&
          time.hour == other.time.hour &&
          selectedClockFaceId == other.selectedClockFaceId &&
          is24HourFormat == other.is24HourFormat;

  @override
  int get hashCode => Object.hash(
        time.second,
        time.minute,
        time.hour,
        selectedClockFaceId,
        is24HourFormat,
      );
}
