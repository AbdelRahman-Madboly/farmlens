import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../l10n/disease_l10n.dart';
import '../models/cycle_log.dart';
import '../providers/live_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/voiceover_provider.dart';
import '../services/voiceover_service.dart';
import '../theme.dart';

enum _AlertFilter { all, high, today }

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  _AlertFilter _filter = _AlertFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LiveProvider>(context, listen: false).markAlertsRead();
    });
  }

  List<CycleLog> _filtered(List<CycleLog> alerts) {
    final now = DateTime.now();
    final startOfDay =
        DateTime(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 1000;
    return switch (_filter) {
      _AlertFilter.all => alerts,
      _AlertFilter.high => alerts.where((a) => a.ccombined >= 0.65).toList(),
      _AlertFilter.today => alerts.where((a) => a.ts >= startOfDay).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;

    return Consumer<LiveProvider>(
      builder: (context, liveProvider, _) {
        final alerts = _filtered(liveProvider.alerts);
        final totalCount = liveProvider.alerts.length;

        return Scaffold(
          backgroundColor: p.surface,
          body: SafeArea(
            child: Column(
              children: [
                // ── App Bar ────────────────────────────────
                Container(
                  color: p.card,
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.alertFeedTitle,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      if (totalCount > 0)
                        Container(
                          constraints: const BoxConstraints(minWidth: 24),
                          height: 24,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          decoration: BoxDecoration(
                            color: p.alert,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                totalCount > 99 ? '99+' : '$totalCount',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Divider(height: 1, thickness: 1, color: p.border),

                // ── Filter Chips ───────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 6),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _FilterChip(
                        label: l10n.filterAll,
                        selected: _filter == _AlertFilter.all,
                        onTap: () => setState(() => _filter = _AlertFilter.all),
                      ),
                      _FilterChip(
                        label: l10n.filterHigh,
                        selected: _filter == _AlertFilter.high,
                        onTap: () =>
                            setState(() => _filter = _AlertFilter.high),
                      ),
                      _FilterChip(
                        label: l10n.filterToday,
                        selected: _filter == _AlertFilter.today,
                        onTap: () =>
                            setState(() => _filter = _AlertFilter.today),
                      ),
                    ],
                  ),
                ),

                // ── Body ───────────────────────────────────
                Expanded(
                  child: alerts.isEmpty
                      ? const _EmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: alerts.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) =>
                              _AlertCard(alert: alerts[i]),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? p.primary : p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? p.primary : p.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : p.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: p.chipBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_outline_rounded,
                size: 44,
                color: p.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noAlertsToday,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.allCropsHealthy,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: p.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final CycleLog alert;
  const _AlertCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = context.watch<SettingsProvider>();
    final voiceover = context.watch<VoiceoverProvider>();
    final lang = settings.locale.languageCode;
    final isPlaying = voiceover.isSpeakingCycle(alert.id);
    final label = localizeDetectionClass(l10n, alert.detectionClass);
    final speech = alert.speechTextForLocale(lang).isNotEmpty
        ? alert.speechTextForLocale(lang)
        : label;
    final baseUrl = settings.deviceBaseUrl;
    final imageUrl = alert.hasImage && baseUrl.isNotEmpty
        ? settings.api().imageUrl(alert.id)
        : null;

    return GestureDetector(
      onTap: () => context.push('/log/${alert.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadiusDirectional.only(
            topEnd: Radius.circular(16),
            bottomEnd: Radius.circular(16),
          ),
          border: Border.all(color: p.border, width: 1),
        ),
        foregroundDecoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: p.alert, width: 4),
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Thumbnail ─────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 58,
                height: 58,
                color: p.chipBg,
                child: imageUrl == null
                    ? Icon(Icons.eco_outlined, size: 24, color: p.primary)
                    : Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.image_not_supported_outlined,
                          size: 22,
                          color: p.textSecondary,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),

            // ── Content ───────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localizeTimeAgo(l10n, alert.ts),
                    style: TextStyle(
                      fontSize: 11,
                      color: p.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _ScorePill(value: alert.ccombined),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.water_drop_outlined,
                              size: 13, color: p.primary),
                          const SizedBox(width: 2),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${alert.moisturePct.toStringAsFixed(0)}%',
                              style: TextStyle(
                                  fontSize: 12, color: p.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.waves_outlined, size: 13, color: p.amber),
                          const SizedBox(width: 2),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${alert.waterPct.toStringAsFixed(0)}%',
                              style: TextStyle(
                                  fontSize: 12, color: p.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),

            // ── Quick Voiceover Button ────────────────
            IconButton(
              tooltip: l10n.speakAlert,
              onPressed: () {
                if (isPlaying) {
                  voiceover.stop();
                } else {
                  voiceover.speakText(
                    text: speech,
                    lang: lang,
                    api: settings.isConfigured ? settings.api() : null,
                    cycleId: alert.id,
                    cueAsset: VoiceoverService.cueAssetForDiagnosis(
                      alert.diagnosisCode,
                      alert: alert.alert,
                    ),
                    rate: settings.ttsRate,
                  );
                }
              },
              icon: Icon(
                isPlaying
                    ? Icons.stop_circle_rounded
                    : Icons.volume_up_rounded,
                color: isPlaying ? p.alert : p.primary,
                size: 24,
              ),
            ),
          ],
        ),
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
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
