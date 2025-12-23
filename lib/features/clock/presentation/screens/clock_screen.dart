import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_durations.dart';
import '../../../../shared/services/screen_service.dart';
import '../../../clock_faces/base/clock_face.dart';
import '../../../clock_faces/base/clock_face_registry.dart';
import '../../../focus_mode/presentation/screens/focus_screen.dart';
import '../../application/clock_notifier.dart';

/// Main clock display screen - pure gesture-driven interface
class ClockScreen extends ConsumerStatefulWidget {
  const ClockScreen({super.key});

  @override
  ConsumerState<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends ConsumerState<ClockScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  PageController? _pageController;
  AnimationController? _galleryController;
  Animation<double>? _galleryAnimation;

  // State
  double _dragStartY = 0;
  bool _isInGalleryMode = false;
  int _currentThemeIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _enableScreenFeatures();

    final faces = ClockFaceRegistry.faces;
    final currentId = ref.read(clockProvider).selectedClockFaceId;
    _currentThemeIndex = faces.indexWhere((f) => f.id == currentId);
    if (_currentThemeIndex < 0) _currentThemeIndex = 0;

    // Use a fixed viewportFraction - animate visual properties instead
    _pageController = PageController(
      initialPage: _currentThemeIndex,
      viewportFraction: 0.7, // 70% viewport for Gallery Mode
    );

    _galleryController = AnimationController(
      vsync: this,
      duration: AppDurations.slow,
    );

    _galleryAnimation = CurvedAnimation(
      parent: _galleryController!,
      curve: Curves.easeOutQuart,
      reverseCurve: Curves.easeInQuart,
    );

    _galleryController!.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() => _isInGalleryMode = false);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _enableScreenFeatures();
    } else if (state == AppLifecycleState.paused) {
      _disableScreenFeatures();
    }
  }

  Future<void> _enableScreenFeatures() async {
    await ScreenService.enableWakelock();
  }

  Future<void> _disableScreenFeatures() async {
    await ScreenService.disableWakelock();
  }

  @override
  void dispose() {
    _pageController?.dispose();
    _galleryController?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _disableScreenFeatures();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentThemeIndex = index);
    final faces = ClockFaceRegistry.faces;
    ref.read(clockProvider.notifier).selectClockFace(faces[index].id);
  }

  void _onVerticalDragStart(DragStartDetails details) {
    _dragStartY = details.globalPosition.dy;
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_isInGalleryMode) return;

    final velocity = details.primaryVelocity ?? 0;
    final screenHeight = MediaQuery.of(context).size.height;
    final dragDistance = details.globalPosition.dy - _dragStartY;

    if (velocity > 300 || dragDistance > screenHeight * 0.2) {
      _showFocusMode(context);
    }
  }

  void _onLongPress() {
    if (_isInGalleryMode) return;

    HapticFeedback.mediumImpact();
    setState(() => _isInGalleryMode = true);
    _galleryController?.forward();
  }

  void _onTap() {
    if (!_isInGalleryMode) return;
    _galleryController?.reverse();
  }

  void _showFocusMode(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const FocusScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: AppDurations.flip,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clockState = ref.watch(clockProvider);
    final currentTime = clockState.time;
    final faces = ClockFaceRegistry.faces;
    final screenSize = MediaQuery.of(context).size;
    final burnInState = ref.watch(burnInProtectionProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: _onVerticalDragStart,
        onVerticalDragEnd: _onVerticalDragEnd,
        onLongPress: _onLongPress,
        onTap: _onTap,
        child: _galleryAnimation == null
            ? const SizedBox()
            : AnimatedBuilder(
                animation: _galleryAnimation!,
                builder: (context, _) {
                  final t = _galleryAnimation!.value;

                  return Stack(
                    children: [
                      Container(color: Colors.black),

                      // PageView - always present, just animate the item appearance
                      Positioned.fill(
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: _onPageChanged,
                          // Allow scrolling in both modes
                          physics: const PageScrollPhysics(),
                          itemCount: faces.length,
                          itemBuilder: (context, index) {
                            return AnimatedBuilder(
                              animation: _pageController!,
                              builder: (context, child) {
                                return _buildClockCard(
                                  faces: faces,
                                  index: index,
                                  currentTime: currentTime,
                                  screenSize: screenSize,
                                  animationValue: t,
                                  burnInOffset: burnInState.offset,
                                );
                              },
                            );
                          },
                        ),
                      ),

                      // Page indicators
                      if (t > 0.3)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 40,
                          child: Opacity(
                            opacity: t,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                faces.length,
                                (index) => AnimatedContainer(
                                  duration: AppDurations.fast,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  width: index == _currentThemeIndex ? 24 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: index == _currentThemeIndex
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildClockCard({
    required List<ClockFaceInfo> faces,
    required int index,
    required DateTime currentTime,
    required Size screenSize,
    required double animationValue,
    required Offset burnInOffset,
  }) {
    final t = animationValue;
    final face = faces[index].factory();

    // Get scroll position
    double scrollDiff = 0;
    if (_pageController != null &&
        _pageController!.position.hasContentDimensions) {
      final page = _pageController!.page ?? _currentThemeIndex.toDouble();
      scrollDiff = page - index;
    }
    final absScrollDiff = scrollDiff.abs();

    // --- Gallery Mode Geometry Logic ---

    // 1. Base Scale Correction
    // Viewport is 0.7. In Normal Mode (t=0), we want the card to be 100% width.
    // So we apply a scale of 1.0 / 0.7 = ~1.43.
    // In Gallery Mode (t=1), we want it to be smaller (floating), say 0.9 of the 0.7 slot (~63% screen).
    const baseNormalScale = 1.43;
    const baseGalleryScale = 0.9;
    final currentBaseScale =
        ui.lerpDouble(baseNormalScale, baseGalleryScale, t)!;

    // Side card horizontal offset
    // In Normal Mode (t=0), the 0.8 viewport fraction causes cards to be too close (overlap).
    // We need to visually push them apart during the swipe.
    // scrollDiff > 0 means the item is to the LEFT. We push it further LEFT (-).
    // scrollDiff < 0 means the item is to the RIGHT. We push it further RIGHT (+).
    // Factors:
    // Normal Mode (t=0): Push sides away (+0.3 width) to prevent overlap but keep them close (touching).
    // Gallery Mode (t=1): Pull sides closer (-0.12 width) to ensure they are visible.
    // We linearly interpolate between these two states.
    final spreadFactor =
        ui.lerpDouble(screenSize.width * 0.3, -screenSize.width * 0.12, t)!;
    final horizontalOffset = -scrollDiff * spreadFactor;

    // 2. Side Card Scaling (3D Effect)
    // Only affects non-centered cards.
    // Gallery Mode Requirement: Side cards shrink to 0.85.
    // Normal Mode: Neighbors are unseen/irrelevant until swipe (where they shouldn't look tiny).
    // Let's use a standard generic scale based on distance.
    final distance = absScrollDiff.clamp(0.0, 1.0);

    // In Gallery Mode: Center=1.0, Side=0.85.
    // Formula: 1.0 - (0.15 * distance)
    final gallerySideScaleFactor = 1.0 - (0.15 * distance);

    // In Normal Mode: Keep it flat (1.0) so swipe looks consistent
    const normalSideScaleFactor = 1.0;

    final sideScaleFactor =
        ui.lerpDouble(normalSideScaleFactor, gallerySideScaleFactor, t)!;

    // Total Scale = Base Correction * Side Factor
    // Normal: 1.25 * 1.0 = 1.25 (Full Screen)
    // Gallery Center: 1.0 * 1.0 = 1.0 (80% viewport)
    // Gallery Side: 1.0 * 0.85 = 0.85 (Smaller peeking card)
    final totalScale = currentBaseScale * sideScaleFactor;

    // 3. Opacity & Visibility
    // Normal Mode: Fade neighbor completely (0.0) when away from center.
    final normalOpacity = (1 - (absScrollDiff * 1.5)).clamp(0.0, 1.0);

    // Gallery Mode: Neighbors visible but dimmed (0.6).
    // Center=1.0, Side=0.6.
    final galleryOpacity = (1 - (absScrollDiff * 0.4)).clamp(0.6, 1.0);

    final itemOpacity = ui.lerpDouble(normalOpacity, galleryOpacity, t)!;

    // 4. Spacing / Padding
    // Gallery Mode needs space between cards.
    // Viewport spacing is implicit, but we might want extra padding.
    // Let's add padding only in Gallery Mode.
    final horizontalPadding = t * 10.0; // 0 -> 10px (~20px gap total)

    // 5. Border Radius
    final borderRadius = t * 32.0;

    final aspectRatio = screenSize.width / screenSize.height;

    // Burn-in Offset Logic
    // Only apply in Normal Mode. Fade out influence as we enter Gallery Mode.
    // At t=0 (Normal), multiplier is 1.0 (Full offset).
    // At t=1 (Gallery), multiplier is 0.0 (No offset, perfectly centered).
    final activeBurnInOffset = burnInOffset * (1.0 - t);

    return Transform.translate(
      offset: Offset(horizontalOffset, 0) + activeBurnInOffset,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Center(
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: Transform.scale(
              scale: totalScale,
              child: Opacity(
                opacity: itemOpacity,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(borderRadius),
                    border: t > 0.1
                        ? Border.all(
                            color: index == _currentThemeIndex
                                ? Colors.grey.shade500.withOpacity(t)
                                : Colors.grey.shade800.withOpacity(t),
                            width: 2,
                          )
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                        borderRadius > 2 ? borderRadius - 2 : 0),
                    child: face.buildClock(context, currentTime),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
