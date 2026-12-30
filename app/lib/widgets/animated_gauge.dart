import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';

class AnimatedGaugeCard extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final int stress;
  final Color activeColor;
  final String sensorSource;

  const AnimatedGaugeCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.stress,
    required this.activeColor,
    required this.sensorSource,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final isStress = stress == 1;
    final color = isStress ? p.alert : activeColor;
    final srcLabel = sensorSource.toLowerCase() == 'esp32'
        ? l10n.sourceEsp32
        : sensorSource.toLowerCase() == 'mock'
            ? l10n.sourceSim
            : l10n.sourceNone;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isStress ? p.alert.withAlpha(110) : p.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: p.textSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: p.chipBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  srcLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: p.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: (value / 100.0).clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, animVal, _) {
              return SizedBox(
                height: 68,
                width: double.infinity,
                child: CustomPaint(
                  painter: _ArcGaugePainter(
                    value: animVal,
                    color: color,
                    trackColor: p.border,
                  ),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${(animVal * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isStress ? p.alert : p.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (isStress ? p.alert : p.primary).withAlpha(24),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isStress
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline_rounded,
                  size: 13,
                  color: isStress ? p.alert : p.primary,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    isStress ? l10n.stressWarning : l10n.optimalStatus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isStress ? p.alert : p.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  final double value;
  final Color color;
  final Color trackColor;

  const _ArcGaugePainter({
    required this.value,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.88;
    final r = math.min(cx - 8, cy - 6);
    if (r <= 4) return;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      math.pi,
      math.pi * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcGaugePainter old) =>
      old.value != value || old.color != color || old.trackColor != trackColor;
}
