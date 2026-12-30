import 'json_utils.dart';
import 'prediction_item.dart';

class LiveData {
  final int ts;
  final String nodeId;
  final int moistureRaw;
  final double moisturePct;
  final int waterRaw;
  final double waterPct;
  final int moistureStress;
  final int waterStress;
  final double cs;
  final double cv;
  final double ccombined;
  final bool alert;
  final String detectionClass;
  final double detectionConf;
  final String cycleId;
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

  const LiveData({
    required this.ts,
    required this.nodeId,
    required this.moistureRaw,
    required this.moisturePct,
    required this.waterRaw,
    required this.waterPct,
    required this.moistureStress,
    required this.waterStress,
    required this.cs,
    required this.cv,
    required this.ccombined,
    required this.alert,
    required this.detectionClass,
    required this.detectionConf,
    required this.cycleId,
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

  factory LiveData.fromJson(Map<String, dynamic> json) {
    final rawPreds = json['top_predictions'];
    final preds = rawPreds is List
        ? rawPreds
            .whereType<Map<String, dynamic>>()
            .map(PredictionItem.fromJson)
            .toList()
        : const <PredictionItem>[];
    return LiveData(
      ts: asInt(json['ts']),
      nodeId: json['node_id']?.toString() ?? '',
      moistureRaw: asInt(json['moisture_raw']),
      moisturePct: asDouble(json['moisture_pct']),
      waterRaw: asInt(json['water_raw']),
      waterPct: asDouble(json['water_pct']),
      moistureStress: asInt(json['moisture_stress']),
      waterStress: asInt(json['water_stress']),
      cs: asDouble(json['cs']),
      cv: asDouble(json['cv']),
      ccombined: asDouble(json['ccombined']),
      alert: asBool(json['alert']),
      detectionClass: json['detection_class']?.toString() ?? '',
      detectionConf: asDouble(json['detection_conf']),
      cycleId: json['cycle_id']?.toString() ?? '',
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

  factory LiveData.empty() {
    return const LiveData(
      ts: 0,
      nodeId: '',
      moistureRaw: 0,
      moisturePct: 0.0,
      waterRaw: 0,
      waterPct: 0.0,
      moistureStress: 0,
      waterStress: 0,
      cs: 0.0,
      cv: 0.0,
      ccombined: 0.0,
      alert: false,
      detectionClass: '',
      detectionConf: 0.0,
      cycleId: '',
    );
  }
}
