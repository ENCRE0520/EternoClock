import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/focus_notifier.dart';
import '../../domain/models/focus_state.dart';
import '../widgets/wavy_circular_progress.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  @override
  Widget build(BuildContext context) {
    final focusState = ref.watch(focusProvider);
    final notifier = ref.read(focusProvider.notifier);

    // Determine which view to show
    final isSetup = focusState.status == FocusStatus.idle ||
        focusState.status == FocusStatus.completed;

    return Scaffold(
      backgroundColor: Colors.black, // Ensure dark background as per images
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeInBack,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: animation.drive(Tween(begin: 0.9, end: 1.0)),
                child: child,
              ),
            );
          },
          child: isSetup
              ? _SetupView(
                  key: const ValueKey('Setup'),
                  durationSeconds: focusState.initialDurationSeconds,
                  onAdjust: notifier.adjustDuration,
                  onStart: () => notifier.startTimer(
                      minutes: focusState.initialDurationSeconds ~/ 60),
                )
              : _ActiveView(
                  key: const ValueKey('Active'),
                  focusState: focusState,
                  notifier: notifier,
                ),
        ),
      ),
    );
  }
}

class _SetupView extends StatelessWidget {
  final int durationSeconds;
  final ValueChanged<int> onAdjust;
  final VoidCallback onStart;

  const _SetupView({
    super.key,
    required this.durationSeconds,
    required this.onAdjust,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    // Format MM:SS
    final minutes = (durationSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (durationSeconds % 60).toString().padLeft(2, '0');

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CircleButton(
                icon: Icons.remove,
                onTap: () => onAdjust(-5),
              ).animate().scale(
                  delay: 100.ms, duration: 400.ms, curve: Curves.easeOutBack),
              const SizedBox(width: 32),
              Text(
                "$minutes:$seconds",
                style: const TextStyle(
                  fontFamily: 'GoogleSansFlex',
                  fontVariations: [
                    FontVariation('ROND', 100),
                    FontVariation('wght', 700),
                  ],
                  fontSize: 96,
                  // fontWeight: FontWeight.bold, // Handled by wght variation
                  color: Colors.white,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ).animate().fadeIn(duration: 600.ms).slide(
                  begin: const Offset(0, -0.2),
                  end: Offset.zero,
                  curve: Curves.easeOut),
              const SizedBox(width: 32),
              _CircleButton(
                icon: Icons.add,
                onTap: () => onAdjust(5),
              ).animate().scale(
                  delay: 200.ms, duration: 400.ms, curve: Curves.easeOutBack),
            ],
          ),
          const SizedBox(height: 64),
          _CapsuleButton(
            icon: Icons.play_arrow,
            onTap: onStart,
            isPrimary: true,
          )
              .animate()
              .slide(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                  duration: 500.ms,
                  curve: Curves.easeOut)
              .fadeIn(delay: 300.ms),
        ],
      ),
    );
  }
}

class _ActiveView extends StatelessWidget {
  final FocusState focusState;
  final FocusNotifier notifier;

  const _ActiveView(
      {super.key, required this.focusState, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final minutes =
        (focusState.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds =
        (focusState.remainingSeconds % 60).toString().padLeft(2, '0');
    final isPaused = focusState.status == FocusStatus.paused;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 48.0), // Generous padding
          child: Row(
            children: [
              // Left: Wavy Progress
              Expanded(
                flex: 4,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: WavyCircularProgressIndicator(
                      value: 1.0 - focusState.progress, // Elapsed Time
                      strokeWidth: 16,
                      backgroundColor: Colors.white10,
                      color: Colors.white,
                      amplitude: 6.0,
                      frequency: 12,
                      hasWavyTrack: false, // Smooth background track
                      shouldAnimate: focusState.status == FocusStatus.running,
                    ),
                  ),
                )
                    .animate()
                    .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.0, 1.0),
                        duration: 600.ms,
                        curve: Curves.easeOutBack)
                    .fadeIn(),
              ),
              const SizedBox(width: 48),
              // Right: Controls
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "$minutes:$seconds",
                      style: const TextStyle(
                        fontFamily: 'GoogleSansFlex',
                        fontVariations: [
                          FontVariation('ROND', 100),
                          FontVariation('wght', 700),
                        ],
                        fontSize: 96, // Large time text
                        // fontWeight: FontWeight.bold, // Handled by wght variation
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ).animate().fadeIn(duration: 500.ms).slide(
                        begin: const Offset(0.2, 0),
                        end: Offset.zero,
                        curve: Curves.easeOut),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _CapsuleButton(
                          icon: isPaused ? Icons.play_arrow : Icons.pause,
                          onTap: isPaused
                              ? () => notifier.startTimer()
                              : notifier.pauseTimer,
                          isPrimary: true,
                          width: 120,
                        )
                            .animate()
                            .slide(
                                begin: const Offset(0, 1),
                                end: Offset.zero,
                                delay: 100.ms,
                                duration: 400.ms,
                                curve: Curves.easeOut)
                            .fadeIn(),
                        const SizedBox(width: 24),
                        _CapsuleButton(
                          icon: Icons.stop,
                          onTap: notifier.stopTimer,
                          isPrimary: false,
                          width: 120,
                        )
                            .animate()
                            .slide(
                                begin: const Offset(0, 1),
                                end: Offset.zero,
                                delay: 200.ms,
                                duration: 400.ms,
                                curve: Curves.easeOut)
                            .fadeIn(),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white12, // Dark grey
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Icon(icon, color: Colors.white, size: 32),
        ),
      ),
    );
  }
}

class _CapsuleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final double width;

  const _CapsuleButton({
    required this.icon,
    required this.onTap,
    this.isPrimary = true,
    this.width = 200, // Default width for Start button
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isPrimary ? Colors.white : Colors.white24,
      borderRadius: BorderRadius.circular(100),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: width,
          padding: const EdgeInsets.symmetric(vertical: 24),
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: isPrimary ? Colors.black : Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }
}
