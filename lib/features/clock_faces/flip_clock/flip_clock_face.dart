import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../clock_faces/base/clock_face.dart';

/// Classic flip clock with animated card flippers.
class FlipClockFace extends ClockFace {
  const FlipClockFace({super.key});

  @override
  String get id => 'flip_clock';

  @override
  String get displayName => 'Flip Clock';

  @override
  String get thumbnailAsset => 'assets/thumbnails/flip_clock.png';

  @override
  String get description => 'Classic retro flip clock with smooth animations';

  @override
  Widget buildClock(BuildContext context, DateTime time) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use constraints for responsive sizing instead of MediaQuery
        final availableWidth = constraints.maxWidth;
        final availableHeight = constraints.maxHeight;
        final isLandscape = availableWidth > availableHeight;

        // Calculate card dimensions
        double cardWidth;

        if (isLandscape) {
          // Landscape: [H][gap][H] [sep] [M][gap][M] (4.6 widths)
          // Fit in Width
          final maxW = (availableWidth * 0.9) / 4.6;
          // Fit in Height (Height = 1.4 * W)
          final maxH = (availableHeight * 0.8) / 1.4;
          cardWidth = math.min(maxW, maxH);
        } else {
          // Portrait:
          // [H][gap][H]
          //    (gap)
          // [M][gap][M]
          // Width: 2 cards + 1 gap (2.1 widths)
          // Height: 2 card heights + 1 large vertical gap (say 0.5 card width)

          // Width check:
          final maxW = (availableWidth * 0.85) / 2.1;

          // Height check:
          // Total H = (1.4 * W) * 2 + (0.5 * W) = 3.3 * W
          final maxH = (availableHeight * 0.8) / 3.3;

          cardWidth = math.min(maxW, maxH);
        }

        final cardHeight = cardWidth * 1.4;
        final gap = cardWidth * 0.1;
        final separatorGap = cardWidth * 0.4;
        final verticalGap = cardWidth * 0.2; // Vertical spacing for portrait

        // Components
        final hourPair = _buildDigitPair(time.hour.toString().padLeft(2, '0'),
            cardWidth, cardHeight, gap, 'hours');

        final minutePair = _buildDigitPair(
            time.minute.toString().padLeft(2, '0'),
            cardWidth,
            cardHeight,
            gap,
            'minutes');

        return Container(
          color: Colors.black, // Deep black background
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: isLandscape ? Axis.horizontal : Axis.vertical,
              child: isLandscape
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        hourPair,
                        _buildSeparator(cardHeight, separatorGap),
                        minutePair,
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        hourPair,
                        SizedBox(height: verticalGap),
                        minutePair,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDigitPair(
      String digits, double width, double height, double gap, String prefix) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 10), // Soft downward shadow
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FlipCard(
            digit: digits[0],
            width: width,
            height: height,
            key: ValueKey('${prefix}_tens'), // Stable key based on position
          ),
          SizedBox(width: gap),
          _FlipCard(
            digit: digits[1],
            width: width,
            height: height,
            key: ValueKey('${prefix}_ones'), // Stable key based on position
          ),
        ],
      ),
    );
  }

  Widget _buildSeparator(double height, double width) {
    return SizedBox(
      width: width,
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _squareDot(width * 0.2), // Scale dots based on width
          _squareDot(width * 0.2),
        ],
      ),
    );
  }

  Widget _squareDot(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF222222), // Darker than card base
        borderRadius: BorderRadius.circular(size * 0.2),
        boxShadow: [
          // Simulated inner shadow using normal shadows (since inset isn't standard)
          // Actually, we can just use a dark color and maybe a subtle white bottom highlight
          // to make it look recessed.
          BoxShadow(
            color: Colors.white.withOpacity(0.05),
            offset: const Offset(0, 1),
            blurRadius: 1,
          ),
        ],
      ),
    );
  }
}

/// Individual flip card with split-flap animation, 3D transform, and dynamic shadows.
class _FlipCard extends StatefulWidget {
  final String digit;
  final double width;
  final double height;
  final Duration duration;

  const _FlipCard({
    super.key,
    required this.digit,
    required this.width,
    required this.height,
    Duration duration = const Duration(milliseconds: 450),
  }) : duration = duration;

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  String _currentDigit = '';
  String _previousDigit = '';

  @override
  void initState() {
    super.initState();
    _currentDigit = widget.digit;
    _previousDigit = widget.digit;

    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    // Use EaseOutBack for a subtle mechanical bounce
    _animation = CurvedAnimation(
      parent: _controller,
      curve: const _SpringCurve(),
    );
  }

  @override
  void didUpdateWidget(_FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.digit != widget.digit) {
      _previousDigit = _currentDigit;
      _currentDigit = widget.digit;

      _controller.forward(from: 0.0).then((_) {
        if (mounted) {
          setState(() {
            _previousDigit = _currentDigit;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          // If not animating, just show the static current digit
          if (!_controller.isAnimating && _controller.isCompleted) {
            return _buildStaticCard(_currentDigit);
          }
          if (!_controller.isAnimating && _controller.isDismissed) {
            return _buildStaticCard(
                _currentDigit); // Or previous, effectively same if stable
          }

          // During animation:
          // 1. Top Half: Next Digit (Static, reveals as flipper goes down)
          // 2. Bottom Half: Previous Digit (Static, gets covered by flipper)
          // 3. Top Flipper: Previous Digit (Rotates 0 -> 90)
          // 4. Bottom Flipper: Next Digit (Rotates -90 -> 0)

          // We split the animation into two phases based on value [0...1] mapping to Tilt [0...pi]
          final tilt = _animation.value * math.pi;

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Top Static (The "Next" digit waiting behind)
              Positioned(
                top: 0,
                child: _buildHalfCard(
                  digit: _currentDigit,
                  isTop: true,
                ),
              ),

              // 2. Bottom Static (The "Previous" digit waiting to be covered)
              Positioned(
                bottom: 0,
                child: _buildHalfCard(
                  digit: _previousDigit,
                  isTop: false,
                ),
              ),

              // 3. The Flipper
              // If tilt < pi/2: We are flipping the Top half of Previous DOWN.
              // If tilt > pi/2: We are showing the Bottom half of Next coming DOWN.
              (tilt <= math.pi / 2)
                  ? Positioned(
                      top: 0,
                      child: Transform(
                        alignment: Alignment.bottomCenter,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateX(tilt),
                        child: _buildHalfCard(
                          digit: _previousDigit,
                          isTop: true,
                          // Add shadow as it goes down
                          shadowOpacity: (tilt / (math.pi / 2)) * 0.5,
                        ),
                      ),
                    )
                  : Positioned(
                      top:
                          0, // Actually we position top but render bottom half logic?
                      // Easier to position bottom and rotate from top
                      bottom: 0,
                      child: Transform(
                        alignment: Alignment.topCenter,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateX(
                              tilt - math.pi), // Map [pi/2...pi] to [-pi/2...0]
                        child: _buildHalfCard(
                          digit: _currentDigit,
                          isTop: false,
                          // Shadow fades out as it lands
                          shadowOpacity:
                              (1 - ((tilt - math.pi / 2) / (math.pi / 2))) *
                                  0.5,
                        ),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStaticCard(String digit) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHalfCard(digit: digit, isTop: true),
        _buildHalfCard(digit: digit, isTop: false),
      ],
    );
  }

  /// Builds either the top or bottom half of the card
  Widget _buildHalfCard({
    required String digit,
    required bool isTop,
    double shadowOpacity = 0.0,
  }) {
    return ClipRect(
      child: Align(
        alignment: isTop ? Alignment.topCenter : Alignment.bottomCenter,
        heightFactor: 0.5,
        child: Container(
          width: widget.width,
          height: widget.height,
          // Use a container to hold custom painting or decoration
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isTop
                  ? [
                      const Color(0xFF3A3A3A), // Upper part top is lighter
                      const Color(
                          0xFF2C2C2C), // Upper part bottom (near seam) darker
                    ]
                  : [
                      const Color(
                          0xFF282828), // Lower part top (near seam) darker
                      const Color(0xFF222222), // Lower part bottom darkest
                    ],
            ),
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Main Digit
              Text(
                digit,
                style: TextStyle(
                  fontFamily: 'GoogleSansFlex',
                  fontVariations: const [
                    FontVariation('wght', 700),
                  ],
                  fontSize: widget.height * 0.80, // 48sp / 60dp ratio
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFE0E0E0),
                  height: 1.0,
                ),
              ),

              // Hinge Line (Centered)
              // This is rendered in the middle of the full container.
              // Since the container is clipped to half (top or bottom),
              // this line will appear at the "seam" where the clip happens.
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: 6, // Thick black line (3px visible on each half)
                  color: Colors.black,
                  width: double.infinity,
                ),
              ),

              // Dynamic Shadow Overlay
              if (shadowOpacity > 0)
                Container(
                  color:
                      Colors.black.withOpacity(shadowOpacity.clamp(0.0, 1.0)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom curve for a mechanical "snap" effect
class _SpringCurve extends Curve {
  const _SpringCurve();

  @override
  double transform(double t) {
    // Subtle bounce
    return Curves.easeOutBack.transform(t);
  }
}
