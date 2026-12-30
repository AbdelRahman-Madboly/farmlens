import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../l10n/disease_l10n.dart';
import '../models/fusion_settings.dart';
import '../providers/connection_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/voiceover_provider.dart';
import '../services/api_service.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _w1 = 0.6;
  double _theta = 0.5;
  String _cropType = 'tomato';

  static const List<String> _cropKeys = [
    'tomato',
    'strawberry',
    'mango',
    'pepper',
    'grape',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    final fs =
        Provider.of<SettingsProvider>(context, listen: false).fusionSettings;
    _w1 = fs.w1;
    _theta = fs.theta;
    _cropType = fs.cropType.toLowerCase();
  }

  String _localizedCrop(AppLocalizations l10n, String key) {
    switch (key) {
      case 'tomato':
        return l10n.cropTomato;
      case 'strawberry':
        return l10n.cropStrawberry;
      case 'mango':
        return l10n.cropMango;
      case 'pepper':
        return l10n.cropPepper;
      case 'grape':
        return l10n.cropGrape;
      default:
        return l10n.cropOther;
    }
  }

  ApiService _api(BuildContext context) =>
      Provider.of<SettingsProvider>(context, listen: false).api();

  Future<void> _postSettings() async {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final fs = FusionSettings(
      w1: _w1,
      w2: double.parse((1.0 - _w1).toStringAsFixed(2)),
      theta: _theta,
      cropType: _cropType,
    );
    final ok = await _api(context).postSettings(fs);
    if (!mounted) return;
    if (ok) {
      settings.updateFusionSettings(fs);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsSaved), backgroundColor: p.primary),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsSaveFailed),
          backgroundColor: p.alert,
        ),
      );
    }
  }

  Future<void> _testConnection() async {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final status = await _api(context).getStatus();
    if (!mounted) return;
    if (status != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.connectedToNode(status.nodeId)),
          backgroundColor: p.primary,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.nodeNotResponding),
          backgroundColor: p.alert,
        ),
      );
    }
  }

  Future<void> _testArabicVoice() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final voiceover = Provider.of<VoiceoverProvider>(context, listen: false);
    await voiceover.speakText(
      text: 'تَنْبِيه تَجْرِيبِي. رُطُوبَة التُّرْبَة سِتُّونَ بِالمِائَة. الأَوْرَاقُ سَلِيمَة.',
      lang: 'ar',
      api: settings.isConfigured ? settings.api() : null,
      cycleId: 'test-arabic-voice',
      cueAsset: 'audio/ar/healthy.wav',
      rate: settings.ttsRate,
      toggleIfSame: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = Provider.of<SettingsProvider>(context);
    final conn = Provider.of<ConnectionProvider>(context);
    final voiceover = Provider.of<VoiceoverProvider>(context);
    final status = conn.nodeStatus;

    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: p.card,
              padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16, vertical: 14),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.settingsTitle,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
              ),
            ),
            Divider(height: 1, thickness: 1, color: p.border),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Language & Appearance ─────────────
                    _SectionHeader(l10n.sectionAppearanceLanguage),
                    _SettingsCard(
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            Text(
                              l10n.languageLabel,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: p.textPrimary,
                              ),
                            ),
                            _SegmentedChoice(
                              leftLabel: l10n.langEnglish,
                              rightLabel: l10n.langArabic,
                              rightSelected: settings.isArabic,
                              onLeft: () =>
                                  settings.setLocale(const Locale('en')),
                              onRight: () =>
                                  settings.setLocale(const Locale('ar')),
                            ),
                          ],
                        ),
                        const _CardDivider(),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            Text(
                              l10n.themeLabel,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: p.textPrimary,
                              ),
                            ),
                            _SegmentedChoice(
                              leftLabel: l10n.themeLight,
                              rightLabel: l10n.themeDark,
                              rightSelected: settings.isDarkMode,
                              onLeft: () =>
                                  settings.setThemeMode(ThemeMode.light),
                              onRight: () =>
                                  settings.setThemeMode(ThemeMode.dark),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Offline Voiceover ─────────────────
                    _SectionHeader(l10n.sectionVoiceover),
                    _SettingsCard(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.autoSpeakAlerts,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.autoSpeakSubtitle,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: settings.autoSpeakAlerts,
                              activeThumbColor: p.primary,
                              onChanged: settings.setAutoSpeakAlerts,
                            ),
                          ],
                        ),
                        const _CardDivider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.voiceSpeed,
                                style: TextStyle(
                                    fontSize: 13, color: p.textPrimary),
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                '${settings.ttsRate.toStringAsFixed(2)}x',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: settings.ttsRate,
                          min: 0.35,
                          max: 0.70,
                          divisions: 7,
                          activeColor: p.primary,
                          inactiveColor: p.border,
                          onChanged: settings.setTtsRate,
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: voiceover.isLoading
                                ? null
                                : _testArabicVoice,
                            icon: Icon(Icons.record_voice_over_rounded,
                                size: 18, color: p.primary),
                            label: Text(
                              l10n.testArabicVoice,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.primary,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              side: BorderSide(color: p.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Node Connection & AI Engine ───────
                    _SectionHeader(l10n.sectionNodeConnection),
                    _SettingsCard(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.deviceLabel,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      settings.deviceBaseUrl.isEmpty
                                          ? l10n.notConfigured
                                          : settings.deviceBaseUrl,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: p.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go('/connect'),
                              child: Text(
                                l10n.change,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const _CardDivider(),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: conn.isConnected ? p.primary : p.alert,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                conn.isConnected
                                    ? l10n.statusConnected
                                    : l10n.notConnected,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _testConnection,
                              child: Text(
                                l10n.test,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (status != null) ...[
                          const _CardDivider(),
                          _StatusReadoutRow(
                            label: l10n.aiEngineLabel,
                            value: localizeAiMode(l10n, status.aiMode),
                          ),
                          const SizedBox(height: 6),
                          _StatusReadoutRow(
                            label: l10n.cameraBackendLabel,
                            value: status.cameraBackend.isEmpty
                                ? '-'
                                : status.cameraBackend,
                          ),
                          const SizedBox(height: 6),
                          _StatusReadoutRow(
                            label: l10n.piperTtsLabel,
                            value: status.ttsPiperAvailable
                                ? l10n.available
                                : l10n.fallbackLocal,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Fusion Weights ────────────────────
                    _SectionHeader(l10n.sectionFusionWeights),
                    _SettingsCard(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.visualWeightW1,
                                style: TextStyle(
                                    fontSize: 13, color: p.textPrimary),
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                _w1.toStringAsFixed(2),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _w1,
                          min: 0.0,
                          max: 1.0,
                          divisions: 20,
                          activeColor: p.primary,
                          inactiveColor: p.border,
                          onChanged: (v) => setState(() => _w1 = v),
                          onChangeEnd: (_) => _postSettings(),
                        ),
                        Text(
                          l10n.soilWeightSummary((1.0 - _w1).toStringAsFixed(2)),
                          style: TextStyle(
                            fontSize: 11,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n.alertThresholdTheta,
                                style: TextStyle(
                                    fontSize: 13, color: p.textPrimary),
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                _theta.toStringAsFixed(2),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _theta,
                          min: 0.1,
                          max: 0.9,
                          divisions: 16,
                          activeColor: p.primary,
                          inactiveColor: p.border,
                          onChanged: (v) => setState(() => _theta = v),
                          onChangeEnd: (_) => _postSettings(),
                        ),
                        Text(
                          l10n.alertThresholdSummary(_theta.toStringAsFixed(2)),
                          style: TextStyle(
                            fontSize: 11,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.cropTypeLabel,
                          style:
                              TextStyle(fontSize: 12, color: p.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _cropKeys.map((key) {
                            final selected = _cropType == key;
                            return GestureDetector(
                              onTap: () {
                                setState(() => _cropType = key);
                                _postSettings();
                              },
                              child: Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? p.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: selected ? p.primary : p.border,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  _localizedCrop(l10n, key),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? Colors.white
                                        : p.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── About ─────────────────────────────
                    _SectionHeader(l10n.sectionAbout),
                    _SettingsCard(
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            l10n.aboutVersion,
                            key: const Key('about-version'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.aboutDescription,
                          style: TextStyle(
                            fontSize: 12,
                            color: p.textSecondary,
                          ),
                        ),
                        const _CardDivider(),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            l10n.aboutOrg,
                            style: TextStyle(
                              fontSize: 12,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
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

class _SegmentedChoice extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final bool rightSelected;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  const _SegmentedChoice({
    required this.leftLabel,
    required this.rightLabel,
    required this.rightSelected,
    required this.onLeft,
    required this.onRight,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          _SegBtn(label: leftLabel, selected: !rightSelected, onTap: onLeft),
          _SegBtn(label: rightLabel, selected: rightSelected, onTap: onRight),
        ],
      ),
    );
  }
}

class _SegBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SegBtn({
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
            const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? p.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : p.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _StatusReadoutRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatusReadoutRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: p.textSecondary),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
      ],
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

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Divider(height: 1, thickness: 0.8, color: p.border),
    );
  }
}
