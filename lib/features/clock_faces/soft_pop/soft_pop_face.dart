import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../clock_faces/base/clock_face.dart';

/// "Soft Pop" clock face with massive rounded digits, random tilts, and Monet colors.
class SoftPopFace extends ClockFace {
  const SoftPopFace({super.key});

  @override
  String get id => 'soft_pop';

  @override
  String get displayName => 'Soft Pop';

  @override
  String get thumbnailAsset => 'assets/thumbnails/soft_pop.png';

  @override
  String get description => 'Massive, colorful, and bubbly digital clock.';

  @override
  Widget buildClock(BuildContext context, DateTime time) {
    // Pure black background for OLED
    return Container(
      color: Colors.black,
      child: _SoftPopFaceContent(time: time),
    );
  }
}

class _SoftPopFaceContent extends StatefulWidget {
  final DateTime time;

  const _SoftPopFaceContent({required this.time});

  @override
  State<_SoftPopFaceContent> createState() => _SoftPopFaceContentState();
}

class _SoftPopFaceContentState extends State<_SoftPopFaceContent> {
  late List<Color> _basePalette;

  @override
  void initState() {
    super.initState();
    _generateNewPalette();
  }

  void _generateNewPalette() {
    // Generate a new random palette for this session using Material 3 Logic.
    // User Update: Colors must be in the "same color family" (Monochromatic/Analogous).

    final random = math.Random();

    // Pick a random base hue for the theme
    final baseHue = random.nextDouble() * 360;

    // Create a spread of Tones (Lightness) to differentiate the digits
    // M3 Dark Mode Primary is Tone 80.
    // We will generate tones roughly around 70-90 to ensure visibility and "pop" on black.
    final tones = [80, 90, 70, 85, 75]; // Tones for digits 0-4

    _basePalette = List.generate(5, (i) {
      // Tight hue shift (max +/- 10 degrees) to keep it in the "same family"
      // but adding subtle richness.
      final hueOffset = (random.nextDouble() * 20 - 10);
      final hue = (baseHue + hueOffset) % 360;

      // Tone to HSL Lightness map (approximate)
      // Tone 100 = 1.0, Tone 0 = 0.0.
      // We use the predefined distinct tones.
      final lightness = tones[i % tones.length] / 100.0;

      // Saturation: M3 is usually slightly desaturated (0.8-0.9) for these tones.
      final saturation = 0.75 + (random.nextDouble() * 0.2); // 0.75 - 0.95

      return HSLColor.fromAHSL(1.0, hue, saturation, lightness).toColor();
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Massive font size (increased from 0.6 to 0.85)
        final isLandscape = constraints.maxWidth > constraints.maxHeight;

        // Massive font size
        // Landscape: Height limited (0.85 of height)
        // Portrait: Width limited (0.55 of width, since 2 digits side-by-side)
        final fontSize = isLandscape
            ? constraints.maxHeight * 0.85
            : constraints.maxWidth * 0.55;

        // Digits and Separator
        // H H : M M
        final hourStr = widget.time.hour.toString().padLeft(2, '0');
        final minuteStr = widget.time.minute.toString().padLeft(2, '0');

        // Logic for 5-minute shuffle
        // We use the same base palette logic, but we shuffle the assignment.
        // Timer is based on wall clock.
        // Shuffle seed changes every 5 minutes.
        final shuffleSeed = (widget.time.hour * 60 + widget.time.minute) ~/ 5;
        final shuffleRandom = math.Random(shuffleSeed);

        // Create a copy to shuffle so we don't mutate the state variable directly in build
        // (though shuffling a local copy is fine).
        final currentColors = List<Color>.from(_basePalette)
          ..shuffle(shuffleRandom);

        final items = [
          _ClockItem(hourStr[0], currentColors[0]),
          _ClockItem(hourStr[1], currentColors[1]),
          _ClockItem(':', currentColors[2]),
          _ClockItem(minuteStr[0], currentColors[3]),
          _ClockItem(minuteStr[1], currentColors[4]),
        ];

        // Generate Widgets first
        final digitWidgets = items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;

          // Seed random with index and value so it doesn't jitter every frame
          // unless value changes. But here we want a stable tilt per "digit position" usually,
          // or maybe per value?
          // User said "independent random tilt".
          // If we use index as seed, the tilt is static per position.
          // If we use value, it changes when number changes.
          // Let's use a combination to make it feel alive but not seizures.
          // Seed with time.minute so ALL angles change every minute.
          final seed = widget.time.minute * 100 + index;
          final random = math.Random(seed);

          // Alternating direction based on index AND minute
          // This ensures it flips every update.
          double direction = (index + widget.time.minute) % 2 == 0 ? -1.0 : 1.0;
          double magnitude = (random.nextDouble() * 6 + 3);

          double angle = direction * magnitude * (math.pi / 180);

          return Align(
            widthFactor: 0.8, // Tighter spacing (overlap)
            child: _AnimatedDigit(
              char: item.char,
              color: item.color,
              fontSize: fontSize,
              targetAngle: angle,
            ),
          );
        }).toList();

        return Center(
          child: isLandscape
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: digitWidgets,
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Hour Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [digitWidgets[0], digitWidgets[1]],
                    ),
                    // Minute Row (skip separator [2])
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [digitWidgets[3], digitWidgets[4]],
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _AnimatedDigit extends StatelessWidget {
  final String char;
  final Color color;
  final double fontSize;
  final double targetAngle;

  const _AnimatedDigit({
    required this.char,
    required this.color,
    required this.fontSize,
    required this.targetAngle,
  });

  @override
  Widget build(BuildContext context) {
    // 0. Smooth layout transition for width changes
    return AnimatedSize(
      clipBehavior: Clip.none,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutExpo,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 600), // Doubled duration
        curve: Curves.easeInOutBack, // Bouncy effect
        tween: Tween<double>(end: targetAngle),
        builder: (context, angle, child) {
          return Transform.rotate(
            angle: angle,
            child: child,
          );
        },
        // 2. Animated transition for character changes
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 600), // Doubled duration
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (currentChild, previousChildren) {
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: <Widget>[
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            );
          },
          transitionBuilder: (Widget child, Animation<double> animation) {
            // Determine if this is the entering (new) or exiting (old) widget
            // based on the key.
            final isEntering = child.key == ValueKey(char);

            return _BlurSlideTransition(
              animation: animation,
              isEntering: isEntering,
              fontSize: fontSize,
              child: child,
            );
          },
          // 3. Smooth color transition animation
          child: TweenAnimationBuilder<Color?>(
            key: ValueKey(char),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            tween: ColorTween(end: color),
            builder: (context, animatedColor, _) {
              return Text(
                char,
                style: TextStyle(
                  fontFamily: 'GoogleSansFlex',
                  fontVariations: const [
                    FontVariation('ROND', 100),
                    FontVariation('wght', 900),
                  ],
                  fontSize: fontSize,
                  color: animatedColor ?? color,
                  height: 1.0,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BlurSlideTransition extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;
  final bool isEntering;
  final double fontSize;

  const _BlurSlideTransition({
    required this.animation,
    required this.child,
    required this.fontSize,
    this.isEntering = true,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        // User Request:
        // Exit: Old digit floats UP (Center -> Top)
        // Enter: New digit floats UP from BELOW (Bottom -> Center)

        double yOffset = 0.0;
        double blur = 0.0;
        double opacity = animation.value;

        // Proportional offset: 50% of the font size
        final double dist = fontSize * 0.5;

        if (isEntering) {
          // Enter: Bottom (dist) -> Center (0.0)
          // animation.value goes 0.0 -> 1.0
          yOffset = (1.0 - animation.value) * dist;
        } else {
          // Exit: Center (0.0) -> Top (-dist)
          // animation.value goes 1.0 -> 0.0 (because it's the secondary animation or we use the same controller logic?)
          // Wait, AnimatedSwitcher transitions:
          // For entering widget: animation goes 0 -> 1.
          // For exiting widget: animation goes 1 -> 0 (reversed automatically by AnimatedSwitcher).

          // So for Exiting (animation 1 -> 0):
          // We want 0.0 -> -dist.
          // At 1.0 (start of exit): 0.0
          // At 0.0 (end of exit): -dist
          yOffset = -(1.0 - animation.value) * dist;
        }

        // Blur:
        // Entering: Blur -> Clear (1.0 -> 0.0) as val goes 0->1
        // Exiting: Clear -> Blur (0.0 -> 1.0) as val goes 1->0
        blur = (1.0 - animation.value) * 10;

        return Transform.translate(
          offset: Offset(0, yOffset),
          child: Opacity(
            opacity: opacity,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _ClockItem {
  final String char;
  final Color color;

  _ClockItem(this.char, this.color);
}
