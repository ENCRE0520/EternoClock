import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/models/focus_state.dart';

class FocusNotifier extends Notifier<FocusState> {
  Timer? _timer;

  @override
  FocusState build() {
    ref.onDispose(_stopTimer);
    return const FocusState();
  }

  void startTimer({int minutes = 25}) {
    // If already running, do nothing
    if (state.status == FocusStatus.running) return;

    // If idle or completed, reset with new duration
    if (state.status == FocusStatus.idle ||
        state.status == FocusStatus.completed) {
      state = state.copyWith(
        status: FocusStatus.running,
        remainingSeconds: minutes * 60,
        initialDurationSeconds: minutes * 60,
      );
    } else {
      // Resume
      state = state.copyWith(status: FocusStatus.running);
    }

    _startTicker();
  }

  void pauseTimer() {
    if (state.status == FocusStatus.running) {
      state = state.copyWith(status: FocusStatus.paused);
      _stopTimer();
    }
  }

  void adjustDuration(int minutesDelta) {
    if (state.status != FocusStatus.idle &&
        state.status != FocusStatus.completed) {
      return;
    }

    final newDuration = state.initialDurationSeconds + (minutesDelta * 60);
    // Minimum 5 minutes
    if (newDuration < 5 * 60) return;

    state = state.copyWith(
      initialDurationSeconds: newDuration,
      remainingSeconds: newDuration,
    );
  }

  void stopTimer() {
    _stopTimer();
    // Reset to initial duration for the next session
    state = state.copyWith(
        status: FocusStatus.idle,
        remainingSeconds: state.initialDurationSeconds);
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(
          remainingSeconds: state.remainingSeconds - 1,
        );
      } else {
        _stopTimer();
        state = state.copyWith(status: FocusStatus.completed);
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }
}

final focusProvider =
    NotifierProvider<FocusNotifier, FocusState>(FocusNotifier.new);
