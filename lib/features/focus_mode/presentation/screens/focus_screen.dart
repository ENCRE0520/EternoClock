import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/focus_notifier.dart';
import '../../domain/models/focus_state.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  double _dragStartY = 0;

  /// Handle swipe up to dismiss
  void _onVerticalDragStart(DragStartDetails details) {
    _dragStartY = details.globalPosition.dy;
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final screenHeight = MediaQuery.of(context).size.height;
    final dragDistance = _dragStartY - details.globalPosition.dy;

    // Swipe up to dismiss (velocity is negative for upward swipes)
    if (velocity < -300 || dragDistance > screenHeight * 0.2) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final focusState = ref.watch(focusProvider);
    final notifier = ref.read(focusProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: _onVerticalDragStart,
        onVerticalDragEnd: _onVerticalDragEnd,
        child: Stack(
          children: [
            // Center Timer
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Circular Progress
                  SizedBox(
                    width: 300,
                    height: 300,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: focusState.progress,
                          strokeWidth: 12,
                          backgroundColor: Colors.white10,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeCap: StrokeCap.round,
                        ),
                        Center(
                          child: Text(
                            _formatTime(focusState.remainingSeconds),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 64,
                              fontWeight: FontWeight.w200,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 60),

                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (focusState.status == FocusStatus.running)
                        _ControlButton(
                          icon: Icons.pause,
                          onTap: notifier.pauseTimer,
                        )
                      else
                        _ControlButton(
                          icon: Icons.play_arrow,
                          onTap: () => notifier.startTimer(),
                        ),
                      const SizedBox(width: 32),
                      _ControlButton(
                        icon: Icons.stop,
                        onTap: () {
                          notifier.stopTimer();
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  if (focusState.status == FocusStatus.completed)
                    const Text(
                      "Focus Session Complete!",
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                    ),
                ],
              ),
            ),

            // Swipe up hint at bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 48,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: Colors.white.withOpacity(0.3),
                      size: 28,
                    ),
                    Text(
                      'Swipe up to close',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white12,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }
}
