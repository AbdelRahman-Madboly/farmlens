import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/live_data.dart';
import '../theme.dart';

class FusionBreakdownCard extends StatelessWidget {
  final LiveData data;
  final double theta;

  const FusionBreakdownCard({
    super.key,
    required this.data,
    required this.theta,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final ccColor = p.statusColorFor(data.ccombined);
    final statusText = data.alert
        ? l10n.alertBadge
        : data.ccombined >= 0.4
            ? l10n.watchBadge
            : l10n.normalBadge;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.fusionBreakdown,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ccColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _MetricRow(
            label: l10n.cvLabel,
            value: data.cv,
            color: p.accent,
          ),
          const SizedBox(height: 10),
          _MetricRow(
            label: l10n.csLabel,
            value: data.cs,
            color: p.amber,
          ),
          const SizedBox(height: 12),
          Divider(color: p.border, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.ccombinedLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  data.ccombined.toStringAsFixed(3),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ccColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final thresholdPos = (theta.clamp(0.05, 0.95) * w);
              return Directionality(
                textDirection: TextDirection.ltr,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: 0,
                          end: data.ccombined.clamp(0.0, 1.0),
                        ),
                        duration: const Duration(milliseconds: 500),
                        builder: (context, val, _) => LinearProgressIndicator(
                          value: val,
                          minHeight: 11,
                          backgroundColor: p.border,
                          valueColor: AlwaysStoppedAnimation<Color>(ccColor),
                        ),
                      ),
                    ),
                    Positioned(
                      left: thresholdPos - 1,
                      top: -2,
                      bottom: -2,
                      child: Container(
                        width: 2.5,
                        decoration: BoxDecoration(
                          color: p.textPrimary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          Text(
            l10n.thresholdLabel(theta.toStringAsFixed(2)),
            style: TextStyle(fontSize: 11, color: p.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _MetricRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value.toStringAsFixed(3),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 450),
            builder: (context, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 6,
              backgroundColor: p.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}
