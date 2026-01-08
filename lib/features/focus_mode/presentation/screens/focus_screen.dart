import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/services/screen_service.dart';
import '../../application/focus_notifier.dart';
import '../../domain/models/focus_state.dart';
import '../widgets/wavy_circular_progress.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  double _dragStartY = 0;

  @override
  void initState() {
    super.initState();
    ScreenService.enableWakelock();
  }

  @override
  void dispose() {
    ScreenService.disableWakelock();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focusState = ref.watch(focusProvider);
    final notifier = ref.read(focusProvider.notifier);

    // Determine which view to show
    final isSetup = focusState.status == FocusStatus.idle ||
        focusState.status == FocusStatus.completed;

    return Scaffold(
      backgroundColor: Colors.black, // Ensure dark background as per images
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (details) {
          _dragStartY = details.globalPosition.dy;
        },
        onVerticalDragUpdate: (details) {
          // Optional: Could add visual feedback (drag down effect) here if needed
        },
        onVerticalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          final dragDistance = details.globalPosition.dy - _dragStartY;
          final screenHeight = MediaQuery.of(context).size.height;

          // Swipe UP logic:
          // 1. Velocity must be negative (upwards) significantly OR
          // 2. Drag distance must be negative (upwards) significantly
          // Note: dragDistance is (end - start). If moving UP, end < start, so dragDistance is negative.

          if (velocity < -300 || dragDistance < -screenHeight * 0.15) {
            Navigator.of(context).pop();
          }
        },
        child: SafeArea(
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;

        // Common Components
        final timeText = Text(
          "$minutes:$seconds",
          style: const TextStyle(
            fontFamily: 'GoogleSansFlex',
            fontVariations: [
              FontVariation('ROND', 100),
              FontVariation('wght', 700),
            ],
            fontSize: 96,
            color: Colors.white,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ).animate().fadeIn(duration: 600.ms).slide(
            begin: const Offset(0, -0.2),
            end: Offset.zero,
            curve: Curves.easeOut);

        final minusButton = _CircleButton(
          icon: Icons.remove,
          onTap: () => onAdjust(-5),
        )
            .animate()
            .scale(delay: 100.ms, duration: 400.ms, curve: Curves.easeOutBack);

        final plusButton = _CircleButton(
          icon: Icons.add,
          onTap: () => onAdjust(5),
        )
            .animate()
            .scale(delay: 200.ms, duration: 400.ms, curve: Curves.easeOutBack);

        final startButton = _CapsuleButton(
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
            .fadeIn(delay: 300.ms);

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLandscape)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    minusButton,
                    const SizedBox(width: 32),
                    timeText,
                    const SizedBox(width: 32),
                    plusButton,
                  ],
                )
              else ...[
                // Portrait Layout: Vertical Stack
                // [ + ]
                // [ Time ]
                // [ - ]
                plusButton,
                const SizedBox(height: 32),
                timeText,
                const SizedBox(height: 32),
                minusButton,
              ],
              const SizedBox(height: 64),
              startButton,
            ],
          ),
        );
      },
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
        final isLandscape = constraints.maxWidth > constraints.maxHeight;

        // Components
        final progressIndicator = Expanded(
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
        );

        final controls = Expanded(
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
        );

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isLandscape ? 48.0 : 24.0,
            vertical: isLandscape ? 0 : 24.0,
          ),
          child: isLandscape
              ? Row(
                  children: [
                    progressIndicator,
                    const SizedBox(width: 48),
                    controls,
                  ],
                )
              : Column(
                  children: [
                    progressIndicator,
                    const SizedBox(height: 32),
                    controls,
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
