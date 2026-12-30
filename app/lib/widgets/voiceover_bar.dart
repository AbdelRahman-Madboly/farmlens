import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../providers/voiceover_provider.dart';
import '../services/voiceover_service.dart';
import '../theme.dart';

class VoiceoverBar extends StatefulWidget {
  final String text;
  final String cycleId;
  final String? diagnosisCode;
  final bool alert;
  final bool onDarkHero;
  final bool compact;

  const VoiceoverBar({
    super.key,
    required this.text,
    required this.cycleId,
    this.diagnosisCode,
    this.alert = false,
    this.onDarkHero = false,
    this.compact = false,
  });

  @override
  State<VoiceoverBar> createState() => _VoiceoverBarState();
}

class _VoiceoverBarState extends State<VoiceoverBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  String _sourceLabel(AppLocalizations l10n, VoiceoverSource source) {
    switch (source) {
      case VoiceoverSource.piPiper:
        return l10n.voiceoverSourcePi;
      case VoiceoverSource.bundledCue:
        return l10n.voiceoverSourceAsset;
      case VoiceoverSource.deviceTts:
        return l10n.voiceoverSourceDevice;
      case VoiceoverSource.none:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = context.watch<SettingsProvider>();
    final voiceover = context.watch<VoiceoverProvider>();

    final isPlaying = voiceover.isSpeakingCycle(widget.cycleId);
    final isLoading =
        voiceover.isLoading && voiceover.activeCycleId == widget.cycleId;

    if (isPlaying && !_waveController.isAnimating) {
      _waveController.repeat();
    } else if (!isPlaying && _waveController.isAnimating) {
      _waveController.stop();
    }

    final fg = widget.onDarkHero ? Colors.white : p.textPrimary;
    final accent = widget.onDarkHero ? Colors.white : p.primary;
    final bg = widget.onDarkHero
        ? Colors.white.withAlpha(32)
        : p.chipBg;
    final border = widget.onDarkHero
        ? Colors.white.withAlpha(64)
        : p.border;

    final rateLabel = '${settings.ttsRate.toStringAsFixed(2)}x';
    final srcText = isPlaying ? _sourceLabel(l10n, voiceover.activeSource) : '';

    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: widget.compact ? 10 : 12,
        vertical: widget.compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        children: [
          Material(
            color: accent.withAlpha(widget.onDarkHero ? 48 : 26),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                if (isPlaying) {
                  voiceover.stop();
                } else {
                  voiceover.speakText(
                    text: widget.text,
                    lang: settings.locale.languageCode,
                    api: settings.isConfigured ? settings.api() : null,
                    cycleId: widget.cycleId,
                    cueAsset: VoiceoverService.cueAssetForDiagnosis(
                      widget.diagnosisCode,
                      alert: widget.alert,
                    ),
                    rate: settings.ttsRate,
                  );
                }
              },
              child: SizedBox(
                width: 40,
                height: 40,
                child: isLoading
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: accent,
                        ),
                      )
                    : Directionality(
                        textDirection: TextDirection.ltr,
                        child: Icon(
                          isPlaying
                              ? Icons.stop_rounded
                              : Icons.play_arrow_rounded,
                          color: accent,
                          size: 24,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isPlaying ? l10n.voiceoverPause : l10n.voiceoverPlay,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 14,
                  child: AnimatedBuilder(
                    animation: _waveController,
                    builder: (context, _) {
                      return Row(
                        children: List.generate(14, (i) {
                          final phase =
                              (_waveController.value * 2 * math.pi) + (i * 0.55);
                          final h = isPlaying
                              ? 4.0 + 10.0 * (0.5 + 0.5 * math.sin(phase))
                              : (4.0 + ((i % 4) * 2.0));
                          return Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Container(
                                width: 3,
                                height: h,
                                decoration: BoxDecoration(
                                  color: isPlaying
                                      ? accent
                                      : fg.withAlpha(90),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (srcText.isNotEmpty) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: accent.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                srcText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
          const SizedBox(width: 6),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => voiceover.cycleSpeed(settings),
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: border),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  rateLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
