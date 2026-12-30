import 'json_utils.dart';
import 'live_data.dart';
import 'prediction_item.dart';

class CycleLog {
  final String id;
  final int ts;
  final String nodeId;
  final double moisturePct;
  final double waterPct;
  final int moistureStress;
  final int waterStress;
  final double cs;
  final double cv;
  final double ccombined;
  final bool alert;
  final String detectionClass;
  final double detectionConf;
  final bool hasImage;
  final String sensorSource;
  final String aiMode;
  final double latencyMs;
  final List<PredictionItem> topPredictions;
  final String scanSource;
  final String diagnosisCode;
  final String guidanceAr;
  final String guidanceEn;
  final String speechTextAr;
  final String speechTextEn;

  const CycleLog({
    required this.id,
    required this.ts,
    required this.nodeId,
    required this.moisturePct,
    required this.waterPct,
    required this.cs,
    required this.cv,
    required this.ccombined,
    required this.alert,
    required this.detectionClass,
    required this.detectionConf,
    this.moistureStress = 0,
    this.waterStress = 0,
    this.hasImage = false,
    this.sensorSource = '',
    this.aiMode = '',
    this.latencyMs = 0.0,
    this.topPredictions = const [],
    this.scanSource = '',
    this.diagnosisCode = '',
    this.guidanceAr = '',
    this.guidanceEn = '',
    this.speechTextAr = '',
    this.speechTextEn = '',
  });

  String guidanceForLocale(String langCode) =>
      langCode == 'ar' ? guidanceAr : guidanceEn;

  String speechTextForLocale(String langCode) =>
      langCode == 'ar' ? speechTextAr : speechTextEn;

  /// Entries from GET /api/logs carry the cycle id as "cycle_id".
  /// "id" is accepted too, for older mock servers.
  factory CycleLog.fromJson(Map<String, dynamic> json) {
    final rawPreds = json['top_predictions'];
    final preds = rawPreds is List
        ? rawPreds
            .whereType<Map<String, dynamic>>()
            .map(PredictionItem.fromJson)
            .toList()
        : const <PredictionItem>[];
    return CycleLog(
      id: (json['cycle_id'] ?? json['id'])?.toString() ?? '',
      ts: asInt(json['ts']),
      nodeId: json['node_id']?.toString() ?? '',
      moisturePct: asDouble(json['moisture_pct']),
      waterPct: asDouble(json['water_pct']),
      moistureStress: asInt(json['moisture_stress']),
      waterStress: asInt(json['water_stress']),
      cs: asDouble(json['cs']),
      cv: asDouble(json['cv']),
      ccombined: asDouble(json['ccombined']),
      alert: asBool(json['alert']),
      detectionClass: json['detection_class']?.toString() ?? '',
      detectionConf: asDouble(json['detection_conf']),
      hasImage: asBool(json['has_image']),
      sensorSource: json['sensor_source']?.toString() ?? '',
      aiMode: json['ai_mode']?.toString() ?? '',
      latencyMs: asDouble(json['latency_ms']),
      topPredictions: preds,
      scanSource: json['scan_source']?.toString() ?? '',
      diagnosisCode: json['diagnosis_code']?.toString() ?? '',
      guidanceAr: json['guidance_ar']?.toString() ?? '',
      guidanceEn: json['guidance_en']?.toString() ?? '',
      speechTextAr: json['speech_text_ar']?.toString() ?? '',
      speechTextEn: json['speech_text_en']?.toString() ?? '',
    );
  }

  factory CycleLog.fromLiveData(LiveData d) {
    return CycleLog(
      id: d.cycleId,
      ts: d.ts,
      nodeId: d.nodeId,
      moisturePct: d.moisturePct,
      waterPct: d.waterPct,
      moistureStress: d.moistureStress,
      waterStress: d.waterStress,
      cs: d.cs,
      cv: d.cv,
      ccombined: d.ccombined,
      alert: d.alert,
      detectionClass: d.detectionClass,
      detectionConf: d.detectionConf,
      hasImage: d.hasImage,
      sensorSource: d.sensorSource,
      aiMode: d.aiMode,
      latencyMs: d.latencyMs,
      topPredictions: d.topPredictions,
      scanSource: d.scanSource,
      diagnosisCode: d.diagnosisCode,
      guidanceAr: d.guidanceAr,
      guidanceEn: d.guidanceEn,
      speechTextAr: d.speechTextAr,
      speechTextEn: d.speechTextEn,
    );
  }

  Map<String, dynamic> toJson() => {
        'cycle_id': id,
        'ts': ts,
        'node_id': nodeId,
        'moisture_pct': moisturePct,
        'water_pct': waterPct,
        'moisture_stress': moistureStress,
        'water_stress': waterStress,
        'cs': cs,
        'cv': cv,
        'ccombined': ccombined,
        'alert': alert,
        'detection_class': detectionClass,
        'detection_conf': detectionConf,
        'has_image': hasImage,
        if (sensorSource.isNotEmpty) 'sensor_source': sensorSource,
        if (aiMode.isNotEmpty) 'ai_mode': aiMode,
        if (latencyMs > 0) 'latency_ms': latencyMs,
        if (topPredictions.isNotEmpty)
          'top_predictions': topPredictions.map((p) => p.toJson()).toList(),
        if (scanSource.isNotEmpty) 'scan_source': scanSource,
        if (diagnosisCode.isNotEmpty) 'diagnosis_code': diagnosisCode,
        if (guidanceAr.isNotEmpty) 'guidance_ar': guidanceAr,
        if (guidanceEn.isNotEmpty) 'guidance_en': guidanceEn,
        if (speechTextAr.isNotEmpty) 'speech_text_ar': speechTextAr,
        if (speechTextEn.isNotEmpty) 'speech_text_en': speechTextEn,
      };
}
