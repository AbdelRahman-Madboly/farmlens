import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../l10n/disease_l10n.dart';
import '../models/cycle_log.dart';
import '../providers/live_provider.dart';
import '../providers/log_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/voiceover_bar.dart';

class LogDetailScreen extends StatelessWidget {
  final String cycleId;
  const LogDetailScreen({super.key, required this.cycleId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final logProvider = Provider.of<LogProvider>(context, listen: false);
    final liveProvider = Provider.of<LiveProvider>(context, listen: false);
    final settings = Provider.of<SettingsProvider>(context);
    final baseUrl = settings.deviceBaseUrl;

    final CycleLog? cycle = logProvider.byId(cycleId) ??
        liveProvider.alerts.where((c) => c.id == cycleId).firstOrNull;

    if (cycle == null) {
      return Scaffold(
        backgroundColor: p.surface,
        body: SafeArea(
          child: Column(
            children: [
              _AppBar(title: l10n.detectionDetails),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_rounded,
                          size: 48, color: p.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        l10n.cycleNotFound,
                        style: TextStyle(fontSize: 16, color: p.textSecondary),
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

    final disease = isDisease(cycle.detectionClass);
    final lang = settings.locale.languageCode;
    final classLabel = localizeDetectionClass(l10n, cycle.detectionClass);
    final guidance = cycle.guidanceForLocale(lang);
    final speech = cycle.speechTextForLocale(lang).isNotEmpty
        ? cycle.speechTextForLocale(lang)
        : (guidance.isNotEmpty ? guidance : classLabel);

    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(title: l10n.detectionDetails),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Zoomable Cycle Image ────────────────
                    _CycleImage(
                      url: cycle.hasImage && baseUrl.isNotEmpty
                          ? settings.api().imageUrl(cycle.id)
                          : null,
                    ),

                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Voiceover & Guidance ──────────
                          VoiceoverBar(
                            text: speech,
                            cycleId: cycle.id,
                            diagnosisCode: cycle.diagnosisCode,
                            alert: cycle.alert,
                          ),
                          if (guidance.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: p.chipBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: p.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.clinicalGuidance,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: p.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    guidance,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: p.textPrimary,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),

                          // ── Top Model Predictions ─────────
                          if (cycle.topPredictions.isNotEmpty) ...[
                            _SectionHeader(l10n.sectionPredictions),
                            _PredictionsCard(predictions: cycle.topPredictions),
                            const SizedBox(height: 18),
                          ],

                          // ── Detection ─────────────────────
                          _SectionHeader(l10n.sectionDetection),
                          _InfoCard(rows: [
                            _InfoRowData(
                              label: l10n.classLabel,
                              value: classLabel,
                            ),
                            _InfoRowData(
                              label: l10n.diseaseScoreCv,
                              valueWidget: _ConfPill(
                                  pct: cycle.detectionConf, disease: disease),
                            ),
                            _InfoRowData(
                              label: l10n.ccombinedLabel,
                              valueWidget: _ScorePill(value: cycle.ccombined),
                            ),
                            _InfoRowData(
                              label: l10n.alertLabel,
                              valueWidget: Text(
                                cycle.alert ? l10n.yes : l10n.no,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: cycle.alert ? p.alert : p.primary,
                                ),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 18),

                          // ── Sensors ────────────────────────
                          _SectionHeader(l10n.sectionSensors),
                          _InfoCard(rows: [
                            _InfoRowData(
                              label: l10n.soilMoisture,
                              value: '${cycle.moisturePct.toStringAsFixed(1)}%',
                              ltr: true,
                              valueColor:
                                  cycle.moisturePct < 30 ? p.alert : p.primary,
                            ),
                            _InfoRowData(
                              label: l10n.waterLevel,
                              value: '${cycle.waterPct.toStringAsFixed(1)}%',
                              ltr: true,
                              valueColor:
                                  cycle.waterPct < 20 ? p.alert : p.primary,
                            ),
                            _InfoRowData(
                              label: l10n.moistureStress,
                              valueWidget:
                                  _StressLabel(stress: cycle.moistureStress == 1),
                            ),
                            _InfoRowData(
                              label: l10n.waterStress,
                              valueWidget:
                                  _StressLabel(stress: cycle.waterStress == 1),
                            ),
                            _InfoRowData(
                              label: l10n.csScore,
                              value: cycle.cs.toStringAsFixed(3),
                              ltr: true,
                            ),
                          ]),
                          const SizedBox(height: 18),

                          // ── Fusion ─────────────────────────
                          _SectionHeader(l10n.sectionFusion),
                          _InfoCard(rows: [
                            _InfoRowData(
                              label: l10n.cvLabel,
                              value: cycle.cv.toStringAsFixed(3),
                              ltr: true,
                            ),
                            _InfoRowData(
                              label: l10n.csLabel,
                              value: cycle.cs.toStringAsFixed(3),
                              ltr: true,
                            ),
                            _InfoRowData(
                              label: l10n.w1Current,
                              value:
                                  settings.fusionSettings.w1.toStringAsFixed(2),
                              ltr: true,
                            ),
                            _InfoRowData(
                              label: l10n.w2Current,
                              value:
                                  settings.fusionSettings.w2.toStringAsFixed(2),
                              ltr: true,
                            ),
                            _InfoRowData(
                              label: l10n.ccombinedLabel,
                              valueWidget: _ScorePill(value: cycle.ccombined),
                            ),
                          ]),
                          const SizedBox(height: 18),

                          // ── Traceability ───────────────────
                          _SectionHeader(l10n.sectionTraceability),
                          _InfoCard(rows: [
                            _InfoRowData(
                              label: l10n.cycleIdLabel,
                              valueWidget: Directionality(
                                textDirection: TextDirection.ltr,
                                child: SelectableText(
                                  cycle.id,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                    color: p.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            _InfoRowData(
                              label: l10n.nodeLabel,
                              value: cycle.nodeId,
                              ltr: true,
                            ),
                            _InfoRowData(
                              label: l10n.timestampLabel,
                              value: formatDateTime(cycle.ts),
                              ltr: true,
                            ),
                          ]),
                          const SizedBox(height: 28),
                        ],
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
}

class _AppBar extends StatelessWidget {
  final String title;
  const _AppBar({required this.title});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      color: p.card,
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            onPressed: () => context.pop(),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: p.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: p.textSecondary,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

class _PredictionsCard extends StatelessWidget {
  final List<dynamic> predictions;
  const _PredictionsCard({required this.predictions});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border, width: 1),
      ),
      child: Column(
        children: predictions.asMap().entries.map((entry) {
          final idx = entry.key;
          final pred = entry.value;
          final pct = (pred.prob * 100).clamp(0.0, 100.0);
          return Padding(
            padding: EdgeInsets.only(bottom: idx < predictions.length - 1 ? 10 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        localizeDetectionClass(l10n, pred.className),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: idx == 0 ? FontWeight.w700 : FontWeight.w500,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '${pct.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: idx == 0 ? p.primary : p.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (pred.prob as double).clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: p.border,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      idx == 0 ? p.primary : p.accent.withAlpha(140),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InfoRowData {
  final String label;
  final String? value;
  final Color? valueColor;
  final Widget? valueWidget;
  final bool ltr;
  const _InfoRowData({
    required this.label,
    this.value,
    this.valueColor,
    this.valueWidget,
    this.ltr = false,
  });
}

class _InfoCard extends StatelessWidget {
  final List<_InfoRowData> rows;
  const _InfoCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border, width: 1),
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final i = entry.key;
          final row = entry.value;
          final textWidget = Text(
            row.value ?? '-',
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13,
              color: row.valueColor ?? p.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        row.label,
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: row.valueWidget ??
                            (row.ltr
                                ? Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: textWidget,
                                  )
                                : textWidget),
                      ),
                    ),
                  ],
                ),
              ),
              if (i < rows.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.8,
                  color: p.border,
                  indent: 14,
                  endIndent: 14,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  final double value;
  const _ScorePill({required this.value});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: p.statusColorFor(value),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          value.toStringAsFixed(2),
          style: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}

class _ConfPill extends StatelessWidget {
  final double pct;
  final bool disease;
  const _ConfPill({required this.pct, required this.disease});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = disease ? p.alert : p.primary;
    return Container(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fg.withAlpha(28),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          '${(pct * 100).toStringAsFixed(0)}%',
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: fg),
        ),
      ),
    );
  }
}

class _StressLabel extends StatelessWidget {
  final bool stress;
  const _StressLabel({required this.stress});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return Text(
      stress ? l10n.yes : l10n.no,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: stress ? p.alert : p.primary,
      ),
    );
  }
}

class _CycleImage extends StatelessWidget {
  final String? url;
  const _CycleImage({required this.url});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return Container(
      width: double.infinity,
      height: 220,
      margin: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: url == null
          ? const _ImageMissing()
          : Stack(
              fit: StackFit.expand,
              children: [
                InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Image.network(
                    url!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _ImageMissing(),
                  ),
                ),
                PositionedDirectional(
                  bottom: 8,
                  end: 8,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(140),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.zoom_in_rounded,
                            size: 13, color: Colors.white),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l10n.pinchToZoom,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 10, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ImageMissing extends StatelessWidget {
  const _ImageMissing();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image_outlined, size: 48, color: p.textSecondary),
        const SizedBox(height: 8),
        Text(
          l10n.noImageStored,
          style: TextStyle(fontSize: 12, color: p.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
