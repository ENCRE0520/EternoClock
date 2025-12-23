import 'package:intl/intl.dart';

/// Time formatting utilities
extension TimeUtils on DateTime {
  /// Format as HH:MM
  String get formattedTime => DateFormat('HH:mm').format(this);

  /// Format as HH:MM:SS
  String get formattedTimeWithSeconds => DateFormat('HH:mm:ss').format(this);

  /// Get hour in 12-hour format
  int get hour12 => hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

  /// Get AM/PM indicator
  String get amPm => hour >= 12 ? 'PM' : 'AM';

  /// Format as date string (e.g., "Dec 22, 2025")
  String get formattedDate => DateFormat('MMM dd, yyyy').format(this);

  /// Format as day of week (e.g., "Monday")
  String get dayOfWeek => DateFormat('EEEE').format(this);
}

/// Duration formatting utilities
extension DurationUtils on Duration {
  /// Format as MM:SS
  String get formattedMinutesSeconds {
    final minutes = inMinutes.remainder(60).abs();
    final seconds = inSeconds.remainder(60).abs();
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Format as HH:MM:SS
  String get formattedHoursMinutesSeconds {
    final hours = inHours.abs();
    final minutes = inMinutes.remainder(60).abs();
    final seconds = inSeconds.remainder(60).abs();
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
