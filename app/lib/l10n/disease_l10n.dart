import 'app_localizations.dart';

/// Maps raw backend detection_class IDs to localized Arabic/English labels.
String localizeDetectionClass(AppLocalizations l10n, String rawClass) {
  final key = rawClass
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  switch (key) {
    case '':
    case 'none':
      return l10n.clsNone;
    case 'tomato_late_blight':
      return l10n.clsTomatoLateBlight;
    case 'tomato_early_blight':
      return l10n.clsTomatoEarlyBlight;
    case 'strawberry_leaf_scorch':
      return l10n.clsStrawberryLeafScorch;
    case 'pepper_bacterial_spot':
      return l10n.clsPepperBacterialSpot;
    case 'tomato_bacterial_spot':
      return l10n.clsTomatoBacterialSpot;
    case 'tomato_leaf_mold':
      return l10n.clsTomatoLeafMold;
    case 'tomato_septoria_leaf_spot':
      return l10n.clsTomatoSeptoriaLeafSpot;
    case 'tomato_spider_mites':
      return l10n.clsTomatoSpiderMites;
    case 'tomato_target_spot':
      return l10n.clsTomatoTargetSpot;
    case 'tomato_yellowleaf_curl_virus':
      return l10n.clsTomatoYellowLeafCurlVirus;
    case 'tomato_mosaic_virus':
      return l10n.clsTomatoMosaicVirus;
    case 'tomato_healthy':
      return l10n.clsTomatoHealthy;
    case 'strawberry_healthy':
      return l10n.clsStrawberryHealthy;
    case 'pepper_healthy':
      return l10n.clsPepperHealthy;
    case 'grape_black_rot':
      return l10n.clsGrapeBlackRot;
    case 'grape_esca':
      return l10n.clsGrapeEsca;
    case 'grape_leaf_blight':
      return l10n.clsGrapeLeafBlight;
    case 'grape_healthy':
      return l10n.clsGrapeHealthy;
    case 'healthy':
    case 'leaf_healthy':
      return l10n.clsLeafHealthy;
    case 'problem':
      return l10n.clsUnknown;
    case 'leaf_chlorosis':
      return l10n.clsLeafChlorosis;
    case 'leaf_necrosis':
      return l10n.clsLeafNecrosis;
    case 'leaf_spot_blight':
      return l10n.clsLeafSpotBlight;
    default:
      return l10n.clsUnknown;
  }
}

String localizeAiMode(AppLocalizations l10n, String mode) {
  switch (mode.trim().toLowerCase()) {
    case 'heuristic':
      return l10n.aiModeHeuristic;
    case 'tflite':
      return l10n.aiModeTflite;
    case 'auto':
    case 'prototype':
      return l10n.aiModeAuto;
    case 'mock':
    default:
      return l10n.aiModeMock;
  }
}

String localizeDiagnosisCode(AppLocalizations l10n, String? code) {
  switch ((code ?? '').trim().toUpperCase()) {
    case 'COMBINED_STRESS':
      return l10n.diagCombinedStress;
    case 'BIOTIC_CONCERN':
      return l10n.diagBioticConcern;
    case 'WATER_STRESS':
      return l10n.diagWaterStress;
    case 'RESERVOIR_LOW':
      return l10n.diagReservoirLow;
    case 'MONITOR_ALERT':
      return l10n.diagMonitorAlert;
    case 'HEALTHY':
    case 'NO_LEAF_OR_IDLE':
    default:
      return l10n.diagHealthy;
  }
}

String localizeTimeAgo(AppLocalizations l10n, int unixTs) {
  if (unixTs <= 0) return l10n.never;
  final diff = DateTime.now().millisecondsSinceEpoch ~/ 1000 - unixTs;
  if (diff < 10) return l10n.justNow;
  if (diff < 60) return l10n.secondsAgo(diff);
  if (diff < 3600) return l10n.minutesAgo(diff ~/ 60);
  return l10n.hoursAgo(diff ~/ 3600);
}
