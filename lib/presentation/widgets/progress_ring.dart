import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../core/constants/app_colors.dart';

/// Circular progress ring used across Home (goal %), Workout (rep/accuracy),
/// and History (steps-style stat cards) — matches the ring motif in every
/// approved mockup.
class ProgressRing extends StatelessWidget {
  final double percent; // 0..1
  final double radius;
  final double lineWidth;
  final Widget? center;
  final Color color;

  const ProgressRing({
    super.key,
    required this.percent,
    this.radius = 28,
    this.lineWidth = 6,
    this.center,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return CircularPercentIndicator(
      radius: radius,
      lineWidth: lineWidth,
      percent: percent.clamp(0.0, 1.0),
      backgroundColor: AppColors.ringTrack,
      progressColor: color,
      circularStrokeCap: CircularStrokeCap.round,
      animation: true,
      animateFromLastPercent: true,
      center: center,
    );
  }
}
