import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/time_utils.dart';
import '../base/clock_face.dart';

/// Minimal digital clock face with clean typography
class MinimalDigitalFace extends ClockFace {
  const MinimalDigitalFace({super.key});

  @override
  String get id => 'minimal_digital';

  @override
  String get displayName => 'Minimal Digital';

  @override
  String get thumbnailAsset => 'assets/thumbnails/minimal_digital.png';

  @override
  String get description => 'Clean, minimalist digital display';

  @override
  Widget buildClock(BuildContext context, DateTime time) {
    return LayoutBuilder(builder: (context, constraints) {
      final availableWidth = constraints.maxWidth;
      // Assume portrait if width < height, though constraints might change aspect ratio
      final isLandscape = constraints.maxWidth > constraints.maxHeight;

      // Responsive font sizing based on available width/height

      final timeFontSize = isLandscape
          ? availableWidth * 0.20
          : availableWidth *
              0.35; // Larger in portrait since splits into two lines
      final dateFontSize =
          isLandscape ? availableWidth * 0.035 : availableWidth * 0.05;

      // Time strings
      final timeStr = time.formattedTime; // "HH:MM"
      final parts = timeStr.split(':');
      final hourStr = parts[0];
      final minuteStr = parts.length > 1 ? parts[1] : '00';

      return Container(
        color: AppColors.backgroundDark,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Time display
              if (isLandscape)
                Text(
                  timeStr,
                  style: TextStyle(
                    fontFamily: 'GoogleSansFlex',
                    fontVariations: const [
                      FontVariation('ROND', 100),
                      FontVariation('wght', 800),
                    ],
                    fontSize: timeFontSize,
                    color: AppColors.clockDigit,
                    letterSpacing: -2,
                    height: 0.9,
                  ),
                )
              else
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      hourStr,
                      style: TextStyle(
                        fontFamily: 'GoogleSansFlex',
                        fontVariations: const [
                          FontVariation('ROND', 100),
                          FontVariation('wght', 800),
                        ],
                        fontSize: timeFontSize,
                        color: AppColors.clockDigit,
                        letterSpacing: -2,
                        height: 0.85,
                      ),
                    ),
                    Text(
                      minuteStr,
                      style: TextStyle(
                        fontFamily: 'GoogleSansFlex',
                        fontVariations: const [
                          FontVariation('ROND', 100),
                          FontVariation('wght',
                              800), // Slightly lighter? No, keep consistent
                        ],
                        fontSize: timeFontSize,
                        color: AppColors.clockDigit
                            .withOpacity(0.7), // Slight fade for minutes?
                        letterSpacing: -2,
                        height: 0.85,
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 16),

              // Seconds indicator
              const _SmoothSecondsIndicator(),

              const SizedBox(height: 24),

              // Date display
              Text(
                '${time.dayOfWeek}  •  ${time.formattedDate}'.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'GoogleSansFlex',
                  fontVariations: const [
                    FontVariation('ROND', 100),
                    FontVariation('wght', 600),
                  ],
                  fontSize: dateFontSize,
                  color: AppColors.textMuted,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _SmoothSecondsIndicator extends StatefulWidget {
  const _SmoothSecondsIndicator();

  @override
  State<_SmoothSecondsIndicator> createState() =>
      _SmoothSecondsIndicatorState();
}

class _SmoothSecondsIndicatorState extends State<_SmoothSecondsIndicator>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      final now = DateTime.now();
      // Calculate smooth progress: (seconds + milliseconds/1000) / 60
      final smoothSeconds = now.second + (now.millisecond / 1000.0);
      setState(() {
        _progress = smoothSeconds / 60.0;
      });
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 12,
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(99),
      ),
      clipBehavior: Clip.antiAlias,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: _progress.clamp(0.0, 1.0),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.clockAccent,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(99)),
          ),
        ),
      ),
    );
  }
}
