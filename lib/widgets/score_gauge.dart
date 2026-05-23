import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Programmatic animated gradient score gauge (CustomPainter + TweenAnimationBuilder).
class ScoreGauge extends StatelessWidget {
  const ScoreGauge({
    super.key,
    this.score = 657,
    this.delta = 7,
    this.minScore = 300,
    this.maxScore = 900,
    this.duration = const Duration(milliseconds: 1500),
  });

  final int score;
  final int delta;
  final int minScore;
  final int maxScore;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _normalizedScore),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return SizedBox(
          height: 200,
          width: double.infinity,
          child: CustomPaint(
            painter: _ScoreGaugePainter(
              progress: animatedValue,
              minScore: minScore,
              maxScore: maxScore,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_drop_up,
                          color: AppColors.gaugeGreen,
                          size: 22,
                        ),
                        Text(
                          '$delta',
                          style: const TextStyle(
                            color: AppColors.gaugeGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    TweenAnimationBuilder<int>(
                      tween: IntTween(begin: minScore, end: score),
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      builder: (_, value, _) => Text(
                        '$value',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          height: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double get _normalizedScore {
    final range = maxScore - minScore;
    if (range <= 0) return 0;
    return ((score - minScore) / range).clamp(0.0, 1.0);
  }
}

class _ScoreGaugePainter extends CustomPainter {
  _ScoreGaugePainter({
    required this.progress,
    required this.minScore,
    required this.maxScore,
  });

  final double progress;
  final int minScore;
  final int maxScore;

  static const _startAngle = math.pi;
  static const _sweepAngle = math.pi;
  static const _strokeWidth = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.85);
    final radius = size.width * 0.38;

    final backgroundPaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromCircle(center: center, radius: radius);

    // Soft inner glow behind the arc (Figma).
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.bottomCenter,
        radius: 0.9,
        colors: [
          AppColors.gaugeGreen.withValues(alpha: 0.12),
          Colors.transparent,
        ],
      ).createShader(arcRect.inflate(24));
    canvas.drawCircle(center, radius * 0.65, glowPaint);

    canvas.drawArc(
      arcRect,
      _startAngle,
      _sweepAngle,
      false,
      backgroundPaint,
    );

    final gradient = SweepGradient(
      startAngle: _startAngle,
      endAngle: _startAngle + _sweepAngle,
      colors: const [
        AppColors.gaugeOrange,
        Color(0xFFEAB308),
        AppColors.gaugeGreen,
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      _startAngle,
      _sweepAngle * progress,
      false,
      progressPaint,
    );

    _drawEndpointLabels(canvas, size, center, radius);
  }

  void _drawEndpointLabels(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
  ) {
    const style = TextStyle(
      fontSize: 12,
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w500,
    );

    final minPainter = TextPainter(
      text: TextSpan(text: '$minScore', style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    minPainter.paint(
      canvas,
      Offset(16, center.dy - 8),
    );

    final maxPainter = TextPainter(
      text: TextSpan(text: '$maxScore', style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    maxPainter.paint(
      canvas,
      Offset(size.width - maxPainter.width - 16, center.dy - 8),
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreGaugePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
