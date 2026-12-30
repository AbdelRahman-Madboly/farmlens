import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_localizations.dart';
import '../l10n/disease_l10n.dart';
import '../models/cycle_log.dart';
import '../providers/log_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../widgets/trend_sparkline.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLogs());
  }

  Future<void> _loadLogs() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final logProvider = Provider.of<LogProvider>(context, listen: false);
    if (settings.deviceBaseUrl.isNotEmpty) {
      await logProvider.loadLogs(settings.api());
    }
  }

  Future<void> _exportLogs() async {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final logProvider = Provider.of<LogProvider>(context, listen: false);
    final cycles = logProvider.cycles;
    if (cycles.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noLogsToExport)),
      );
      return;
    }

    final jsonList = cycles.map((c) => c.toJson()).toList();
    final jsonStr = const JsonEncoder.withIndent('  ').convert(jsonList);
    await Share.share(jsonStr, subject: 'FarmLens cycle log');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.logExported),
        backgroundColor: p.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;

    return Consumer<LogProvider>(
      builder: (context, logProvider, _) {
        final cycles = logProvider.cycles;
        final alertCount = cycles.where((c) => c.alert).length;
        final lastTs = cycles.isNotEmpty ? cycles.first.ts : 0;

        return Scaffold(
          backgroundColor: p.surface,
          body: SafeArea(
            child: Column(
              children: [
                // ── App Bar ───────────────────────────
                Container(
                  color: p.card,
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.traceabilityLog,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _exportLogs,
                        icon: Icon(Icons.ios_share_rounded,
                            size: 16, color: p.primary),
                        label: Text(
                          l10n.exportLabel,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: p.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, thickness: 1, color: p.border),

                // ── Summary Strip ──────────────────────
                if (!logProvider.isLoading && cycles.isNotEmpty)
                  Container(
                    width: double.infinity,
                    color: p.chipBg,
                    padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 16, vertical: 8),
                    child: Text(
                      l10n.logSummary(
                        cycles.length,
                        alertCount,
                        localizeTimeAgo(l10n, lastTs),
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: p.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                // ── Body ──────────────────────────────
                Expanded(child: _buildBody(logProvider, cycles)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(LogProvider logProvider, List<CycleLog> cycles) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;

    if (logProvider.isLoading) return const _ShimmerList();

    if (logProvider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off_rounded, size: 48, color: p.textSecondary),
              const SizedBox(height: 12),
              Text(
                logProvider.error!,
                style: TextStyle(color: p.textSecondary, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadLogs,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.retry),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (cycles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.noCyclesLogged,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: p.textSecondary,
              height: 1.6,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: p.primary,
      onRefresh: _loadLogs,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: cycles.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return TrendSparklineCard(cycles: cycles);
          }
          return _LogRow(cycle: cycles[i - 1]);
        },
      ),
    );
  }
}

class _ShimmerList extends StatefulWidget {
  const _ShimmerList();

  @override
  State<_ShimmerList> createState() => _ShimmerListState();
}

class _ShimmerListState extends State<_ShimmerList>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.4, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, _) => ListView.builder(
        itemCount: 5,
        itemBuilder: (context, i) => Opacity(
          opacity: _opacity.value,
          child: Container(
            height: 68,
            margin: const EdgeInsetsDirectional.symmetric(
                horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: p.border,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  final CycleLog cycle;
  const _LogRow({required this.cycle});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = context.watch<SettingsProvider>();
    final baseUrl = settings.deviceBaseUrl;
    final imageUrl = cycle.hasImage && baseUrl.isNotEmpty
        ? settings.api().imageUrl(cycle.id)
        : null;

    return InkWell(
      onTap: () => context.push('/log/${cycle.id}'),
      child: Container(
        margin: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border, width: 1),
        ),
        child: Row(
          children: [
            // ── Thumbnail preview ───────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 48,
                height: 48,
                color: p.chipBg,
                child: imageUrl == null
                    ? Icon(Icons.eco_outlined, size: 22, color: p.primary)
                    : Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.image_outlined,
                          size: 20,
                          color: p.textSecondary,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),

            // ── Detection + Date / Cycle ID ─────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizeDetectionClass(l10n, cycle.detectionClass),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${formatDate(cycle.ts)} · ${formatTime(cycle.ts)}  ·  ${cycle.moisturePct.toStringAsFixed(0)}%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: p.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // ── Score + alert dot ────────────────────
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _ScorePill(value: cycle.ccombined),
                if (cycle.alert) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: p.alert,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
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
