import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/constants/app_durations.dart';

/// Screen service for managing wakelock and burn-in protection
class ScreenService {
  ScreenService._();

  static int _wakelockRefCount = 0;

  /// Enable screen wakelock (keep screen on)
  ///
  /// Increments the reference count. If count moves from 0 to 1, wakelock is enabled.
  static Future<void> enableWakelock() async {
    _wakelockRefCount++;
    if (_wakelockRefCount == 1) {
      try {
        await WakelockPlus.enable();
        debugPrint('Wakelock enabled (ref count: $_wakelockRefCount)');
      } catch (e) {
        debugPrint('Failed to enable wakelock: $e');
        // Rollback ref count if failed (optional, but good for consistency)
        _wakelockRefCount--;
      }
    } else {
      debugPrint('Wakelock ref count incremented: $_wakelockRefCount');
    }
  }

  /// Disable screen wakelock
  ///
  /// Decrements the reference count. If count drops to 0, wakelock is disabled.
  static Future<void> disableWakelock() async {
    if (_wakelockRefCount > 0) {
      _wakelockRefCount--;
      if (_wakelockRefCount == 0) {
        try {
          await WakelockPlus.disable();
          debugPrint('Wakelock disabled (ref count: 0)');
        } catch (e) {
          debugPrint('Failed to disable wakelock: $e');
        }
      } else {
        debugPrint('Wakelock ref count decremented: $_wakelockRefCount');
      }
    } else {
      debugPrint('Wakelock disable called but ref count is already 0');
    }
  }

  /// Check if wakelock is currently effective
  static Future<bool> get isWakelockEnabled async => _wakelockRefCount > 0;
}

/// Burn-in protection state
class BurnInProtectionState {
  final Offset offset;
  final DateTime lastUpdate;

  const BurnInProtectionState({
    this.offset = Offset.zero,
    required this.lastUpdate,
  });

  BurnInProtectionState copyWith({
    Offset? offset,
    DateTime? lastUpdate,
  }) {
    return BurnInProtectionState(
      offset: offset ?? this.offset,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }
}

/// Burn-in protection notifier for subtle screen movement
class BurnInProtectionNotifier extends Notifier<BurnInProtectionState> {
  Timer? _timer;
  final Random _random = Random();

  @override
  BurnInProtectionState build() {
    ref.onDispose(_dispose);
    _startProtection();
    return BurnInProtectionState(lastUpdate: DateTime.now());
  }

  void _startProtection() {
    _timer = Timer.periodic(AppDurations.burnInProtection, (_) {
      _updateOffset();
    });
  }

  void _updateOffset() {
    // Random offset between -3 and +3 pixels
    final newOffset = Offset(
      (_random.nextDouble() - 0.5) * 6,
      (_random.nextDouble() - 0.5) * 6,
    );
    state = state.copyWith(
      offset: newOffset,
      lastUpdate: DateTime.now(),
    );
  }

  void _dispose() {
    _timer?.cancel();
  }
}

/// Provider for burn-in protection
final burnInProtectionProvider =
    NotifierProvider<BurnInProtectionNotifier, BurnInProtectionState>(
  BurnInProtectionNotifier.new,
);

/// Widget that applies burn-in protection offset to its child
class BurnInProtectionWrapper extends ConsumerWidget {
  final Widget child;

  const BurnInProtectionWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final burnInState = ref.watch(burnInProtectionProvider);

    return AnimatedContainer(
      duration: AppDurations.slow,
      curve: Curves.easeInOut,
      transform: Matrix4.translationValues(
        burnInState.offset.dx,
        burnInState.offset.dy,
        0,
      ),
      child: child,
    );
  }
}
