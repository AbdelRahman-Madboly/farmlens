import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/cycle_log.dart';
import '../theme.dart';

class TrendSparklineCard extends StatelessWidget {
  final List<CycleLog> cycles;

  const TrendSparklineCard({super.key, required this.cycles});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final recent = cycles.take(24).toList().reversed.toList();

    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.trendTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              _LegendDot(color: p.accent, label: l10n.soilMoisture),
              _LegendDot(color: p.alert, label: l10n.ccombinedLabel),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 64,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(
                cycles: recent,
                moistureColor: p.accent,
                riskColor: p.alert,
                gridColor: p.border,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: p.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<CycleLog> cycles;
  final Color moistureColor;
  final Color riskColor;
  final Color gridColor;

  const _SparklinePainter({
    required this.cycles,
    required this.moistureColor,
    required this.riskColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    canvas.drawLine(
      Offset(0, midY),
      Offset(size.width, midY),
      Paint()
        ..color = gridColor
        ..strokeWidth = 0.8,
    );

    if (cycles.isEmpty) return;

    final moisturePts = <Offset>[];
    final riskPts = <Offset>[];
    final n = cycles.length;
    for (var i = 0; i < n; i++) {
      final x = n == 1 ? size.width / 2 : (i / (n - 1)) * size.width;
      final mNorm = (cycles[i].moisturePct / 100.0).clamp(0.0, 1.0);
      final rNorm = cycles[i].ccombined.clamp(0.0, 1.0);
      moisturePts.add(Offset(x, size.height * (1.0 - mNorm * 0.85 - 0.08)));
      riskPts.add(Offset(x, size.height * (1.0 - rNorm * 0.85 - 0.08)));
    }

    _drawSeries(canvas, size, moisturePts, moistureColor, fill: true);
    _drawSeries(canvas, size, riskPts, riskColor, fill: false);
  }

  void _drawSeries(
    Canvas canvas,
    Size size,
    List<Offset> pts,
    Color color, {
    required bool fill,
  }) {
    if (pts.length == 1) {
      canvas.drawCircle(pts.first, 3.5, Paint()..color = color);
      return;
    }
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    if (fill) {
      final area = Path.from(path)
        ..lineTo(pts.last.dx, size.height)
        ..lineTo(pts.first.dx, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..color = color.withAlpha(32)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.cycles != cycles ||
      old.moistureColor != moistureColor ||
      old.riskColor != riskColor;
}
