/// App duration constants for animations and timers
class AppDurations {
  AppDurations._();

  // Animation durations
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration flip = Duration(milliseconds: 400);

  // Burn-in protection interval
  static const Duration burnInProtection = Duration(minutes: 2);

  // Clock update interval
  static const Duration clockTick = Duration(seconds: 1);

  // Focus mode defaults
  static const Duration pomodoroWork = Duration(minutes: 25);
  static const Duration pomodoroShortBreak = Duration(minutes: 5);
  static const Duration pomodoroLongBreak = Duration(minutes: 15);
}
