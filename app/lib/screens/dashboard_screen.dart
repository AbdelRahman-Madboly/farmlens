import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../l10n/disease_l10n.dart';
import '../models/live_data.dart';
import '../providers/connection_provider.dart';
import '../providers/live_provider.dart';
import '../providers/log_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';
import '../widgets/animated_gauge.dart';
import '../widgets/fusion_breakdown_card.dart';
import '../widgets/voiceover_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _lastAlertCycleId = '';
  LiveProvider? _liveProvider;
  Timer? _startRetryTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _liveProvider = Provider.of<LiveProvider>(context, listen: false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startPollingWithRetry();
    });
  }

  void _startPollingWithRetry() {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final live = Provider.of<LiveProvider>(context, listen: false);

    if (settings.deviceBaseUrl.isNotEmpty) {
      live.startPolling(settings.api());
      return;
    }

    int attempts = 0;
    _startRetryTimer = Timer.periodic(const Duration(milliseconds: 200), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      attempts++;
      final s = Provider.of<SettingsProvider>(context, listen: false);
      if (s.deviceBaseUrl.isNotEmpty) {
        t.cancel();
        Provider.of<LiveProvider>(context, listen: false).startPolling(s.api());
      } else if (attempts >= 25) {
        t.cancel();
      }
    });
  }

  void _manualRefresh() {
    _startRetryTimer?.cancel();
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final live = Provider.of<LiveProvider>(context, listen: false);
    if (settings.deviceBaseUrl.isNotEmpty) {
      live.stopPolling();
      live.startPolling(settings.api());
    }
  }

  Future<void> _scanNow() async {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final live = Provider.of<LiveProvider>(context, listen: false);
    final logs = Provider.of<LogProvider>(context, listen: false);

    if (!settings.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.scanFailed), backgroundColor: p.alert),
      );
      return;
    }

    final result = await live.scanNow(settings.api());
    if (!mounted) return;
    if (result != null) {
      await logs.loadLogs(settings.api());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.scanComplete}: ${localizeDetectionClass(l10n, result.detectionClass)}',
          ),
          backgroundColor: p.primary,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.scanFailed), backgroundColor: p.alert),
      );
    }
  }

  void _checkAndShowAlertSnackBar(LiveData data) {
    if (isNewAlert(data, _lastAlertCycleId)) {
      _lastAlertCycleId = data.cycleId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context)!;
        final p = context.palette;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.alertPrefix(
                localizeDetectionClass(l10n, data.detectionClass),
              ),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            backgroundColor: p.alert,
            duration: const Duration(seconds: 4),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _startRetryTimer?.cancel();
    _liveProvider?.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final settings = context.watch<SettingsProvider>();

    return Consumer2<LiveProvider, ConnectionProvider>(
      builder: (context, liveProvider, connProvider, _) {
        final data = liveProvider.latest;
        final isEmpty = data.cycleId.isEmpty;
        final isError = connProvider.state == DeviceConnectionState.error;

        _checkAndShowAlertSnackBar(data);

        return Scaffold(
          backgroundColor: p.surface,
          body: SafeArea(
            child: Column(
              children: [
                _LiveHeaderBar(
                  isConnected: connProvider.isConnected && !isError,
                  aiMode: data.aiMode.isNotEmpty
                      ? data.aiMode
                      : (connProvider.nodeStatus?.aiMode ?? ''),
                  cameraBackend: connProvider.nodeStatus?.cameraBackend ?? '',
                  settings: settings,
                  onRefresh: _manualRefresh,
                ),
                Expanded(
                  child: isError
                      ? _ErrorState(onRetry: _manualRefresh)
                      : isEmpty
                          ? const _LoadingState()
                          : RefreshIndicator(
                              color: p.primary,
                              onRefresh: () async => _manualRefresh(),
                              child: _DashboardBody(
                                data: data,
                                settings: settings,
                                isScanning: liveProvider.isScanning,
                                onScanNow: _scanNow,
                              ),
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

class _LiveHeaderBar extends StatelessWidget {
  final bool isConnected;
  final String aiMode;
  final String cameraBackend;
  final SettingsProvider settings;
  final VoidCallback onRefresh;

  const _LiveHeaderBar({
    required this.isConnected,
    required this.aiMode,
    required this.cameraBackend,
    required this.settings,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final modeText = aiMode.isNotEmpty ? localizeAiMode(l10n, aiMode) : '';

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [p.heroHealthyStart, p.heroHealthyEnd],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child:
                    const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.appTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: p.textPrimary,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: settings.toggleLocale,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: p.chipBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.border),
                  ),
                  child: Text(
                    settings.isArabic ? 'EN' : 'عربي',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: p.primary,
                    ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints:
                    const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
                onPressed: settings.toggleThemeMode,
                tooltip:
                    settings.isDarkMode ? l10n.themeLight : l10n.themeDark,
                icon: Icon(
                  settings.isDarkMode
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  size: 19,
                  color: p.textSecondary,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints:
                    const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
                icon: Icon(Icons.refresh_rounded,
                    size: 19, color: p.textSecondary),
                onPressed: onRefresh,
                tooltip: l10n.refresh,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isConnected ? p.accent : p.alert,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      isConnected ? l10n.statusConnected : l10n.statusOffline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: p.textSecondary),
                    ),
                  ),
                ],
              ),
              if (modeText.isNotEmpty)
                Text(
                  '· $modeText',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: p.primary,
                  ),
                ),
              if (cameraBackend.isNotEmpty)
                Text(
                  '· $cameraBackend',
                  style: TextStyle(fontSize: 11, color: p.textSecondary),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: p.primary),
          const SizedBox(height: 16),
          Text(
            l10n.statusConnecting,
            style: TextStyle(color: p.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 48, color: p.textSecondary),
            const SizedBox(height: 12),
            Text(
              l10n.nodeOfflineTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.nodeOfflineSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: p.textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final LiveData data;
  final SettingsProvider settings;
  final bool isScanning;
  final VoidCallback onScanNow;

  const _DashboardBody({
    required this.data,
    required this.settings,
    required this.isScanning,
    required this.onScanNow,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroCropHealthCard(
            data: data,
            settings: settings,
            isScanning: isScanning,
            onScanNow: onScanNow,
          ),
          const SizedBox(height: 14),
          FusionBreakdownCard(
            data: data,
            theta: settings.fusionSettings.theta,
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 290) {
                return Column(
                  children: [
                    AnimatedGaugeCard(
                      label: l10n.soilMoisture,
                      value: data.moisturePct,
                      icon: Icons.water_drop_outlined,
                      stress: data.moistureStress,
                      activeColor: p.primary,
                      sensorSource: data.sensorSource,
                    ),
                    const SizedBox(height: 12),
                    AnimatedGaugeCard(
                      label: l10n.waterLevel,
                      value: data.waterPct,
                      icon: Icons.waves_outlined,
                      stress: data.waterStress,
                      activeColor: p.amber,
                      sensorSource: data.sensorSource,
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AnimatedGaugeCard(
                      label: l10n.soilMoisture,
                      value: data.moisturePct,
                      icon: Icons.water_drop_outlined,
                      stress: data.moistureStress,
                      activeColor: p.primary,
                      sensorSource: data.sensorSource,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedGaugeCard(
                      label: l10n.waterLevel,
                      value: data.waterPct,
                      icon: Icons.waves_outlined,
                      stress: data.waterStress,
                      activeColor: p.amber,
                      sensorSource: data.sensorSource,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          _CycleInfoCard(data: data),
        ],
      ),
    );
  }
}

class _HeroCropHealthCard extends StatelessWidget {
  final LiveData data;
  final SettingsProvider settings;
  final bool isScanning;
  final VoidCallback onScanNow;

  const _HeroCropHealthCard({
    required this.data,
    required this.settings,
    required this.isScanning,
    required this.onScanNow,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final lang = settings.locale.languageCode;
    final healthy = data.detectionClass.toLowerCase().contains('healthy');

    final List<Color> gradientColors;
    if (data.alert || data.ccombined >= 0.65) {
      gradientColors = [p.heroAlertStart, p.heroAlertEnd];
    } else if (data.ccombined >= 0.4 || (!healthy && data.cv >= 0.35)) {
      gradientColors = [p.heroWarnStart, p.heroWarnEnd];
    } else {
      gradientColors = [p.heroHealthyStart, p.heroHealthyEnd];
    }

    final classLabel = localizeDetectionClass(l10n, data.detectionClass);
    final guidance = data.guidanceForLocale(lang);
    final speech = data.speechTextForLocale(lang).isNotEmpty
        ? data.speechTextForLocale(lang)
        : (guidance.isNotEmpty ? guidance : classLabel);

    final showPrototypeBadge =
        data.aiMode.isEmpty || data.aiMode == 'mock' || data.aiMode == 'heuristic';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withAlpha(64),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(36),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      healthy ? Icons.verified_rounded : Icons.biotech_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        l10n.aiDetection,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (showPrototypeBadge)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(45),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withAlpha(70)),
                  ),
                  child: Text(
                    l10n.prototypeAiBadge,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classLabel,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.25,
                      ),
                    ),
                    if (data.diagnosisCode.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        localizeDiagnosisCode(l10n, data.diagnosisCode),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withAlpha(220),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${(data.detectionConf * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      l10n.confidenceLabel,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withAlpha(210),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (guidance.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              guidance,
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.white.withAlpha(235),
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 14),
          VoiceoverBar(
            text: speech,
            cycleId: data.cycleId,
            diagnosisCode: data.diagnosisCode,
            alert: data.alert,
            onDarkHero: true,
            compact: true,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isScanning ? null : onScanNow,
              icon: isScanning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF0D5C46),
                      ),
                    )
                  : const Icon(Icons.document_scanner_rounded, size: 18),
              label: Text(
                isScanning ? l10n.scanningNow : l10n.scanNow,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0D5C46),
                disabledBackgroundColor: Colors.white.withAlpha(180),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CycleInfoCard extends StatelessWidget {
  final LiveData data;
  const _CycleInfoCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.cycleInfo,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          _InfoRow(label: l10n.cycleIdLabel, value: data.cycleId, ltr: true),
          _InfoRow(label: l10n.nodeLabel, value: data.nodeId, ltr: true),
          _InfoRow(
            label: l10n.updatedLabel,
            value: localizeTimeAgo(l10n, data.ts),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool ltr;
  const _InfoRow({
    required this.label,
    required this.value,
    this.ltr = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final valWidget = Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: p.textPrimary,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: p.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ltr
                  ? Directionality(
                      textDirection: TextDirection.ltr,
                      child: valWidget,
                    )
                  : valWidget,
            ),
          ),
        ],
      ),
    );
  }
}
