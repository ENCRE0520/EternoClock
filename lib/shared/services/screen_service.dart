import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/constants/app_durations.dart';

/// Screen service for managing wakelock and burn-in protection
class ScreenService {
  ScreenService._();

  static bool _isWakelockEnabled = false;

  /// Enable screen wakelock (keep screen on)
  static Future<void> enableWakelock() async {
    if (!_isWakelockEnabled) {
      try {
        await WakelockPlus.enable();
        debugPrint('Wakelock enabled');
        _isWakelockEnabled = true;
      } catch (e) {
        debugPrint('Failed to enable wakelock: $e');
      }
    }
  }

  /// Disable screen wakelock
  static Future<void> disableWakelock() async {
    if (_isWakelockEnabled) {
      try {
        await WakelockPlus.disable();
        debugPrint('Wakelock disabled');
        _isWakelockEnabled = false;
      } catch (e) {
        debugPrint('Failed to disable wakelock: $e');
      }
    }
  }

  /// Check if wakelock is enabled
  static Future<bool> get isWakelockEnabled async => _isWakelockEnabled;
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
