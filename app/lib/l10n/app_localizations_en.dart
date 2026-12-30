// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FarmLens';

  @override
  String get appTagline => 'Crop health monitoring prototype';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navCamera => 'Camera';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navLog => 'Log';

  @override
  String get navSettings => 'Settings';

  @override
  String get splashSearching => 'Looking for your FarmLens node…';

  @override
  String get splashConnecting => 'Connecting to your node…';

  @override
  String get findNodeTitle => 'Find my node (recommended)';

  @override
  String get findNodeScanning => 'Searching local network…';

  @override
  String get findNodeSubtitle => 'Looks on this phone\'s Wi-Fi and hotspot';

  @override
  String get scanEmptyHelp =>
      'Nothing found. Turn on the phone hotspot named FarmLens (password 00000000), power the Pi and wait about a minute for it to join.';

  @override
  String get orEnterManually => 'or enter manually';

  @override
  String get manualConnection => 'Manual Connection';

  @override
  String get deviceHostLabel => 'Device IP Address or Hostname';

  @override
  String deviceHostHint(String hostname) {
    return 'Node IP address or $hostname';
  }

  @override
  String get portLabel => 'Port';

  @override
  String get portHelper => 'The Raspberry Pi node serves the API on port 8000';

  @override
  String get apiKeyLabel => 'API key (optional)';

  @override
  String get apiKeyHint => 'Only if API_KEY is set on the node';

  @override
  String get connectButton => 'Connect';

  @override
  String get connectArrow => 'Connect →';

  @override
  String get recentLabel => 'Recent:';

  @override
  String get errInvalidIpv4 => 'Enter a valid IPv4 address';

  @override
  String get errInvalidPort => 'Enter a valid port (1–65535)';

  @override
  String get errNoNodeFound =>
      'No node found. Check the hotspot is named FarmLens with password 00000000 and the Pi is powered on, then try again.';

  @override
  String get errSameNetwork =>
      'Check the phone and the node are on the same network';

  @override
  String errTimeout(int seconds) {
    return 'Node not responding after $seconds seconds';
  }

  @override
  String errLocalReach(String host) {
    return 'Could not reach $host. Check the node is on the same network, or use its IP address';
  }

  @override
  String get errGenericConnect => 'Could not connect to device';

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusConnecting => 'Connecting to node…';

  @override
  String get nodeOfflineTitle => 'Node offline';

  @override
  String get nodeOfflineSubtitle => 'Could not reach the FarmLens node';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get prototypeAiBadge => 'Prototype AI';

  @override
  String get scanNow => 'Scan Now';

  @override
  String get scanningNow => 'Scanning…';

  @override
  String get scanComplete => 'Scan completed';

  @override
  String get scanFailed => 'Scan failed: check node connection';

  @override
  String get aiDetection => 'AI Detection';

  @override
  String get confidenceLabel => 'Confidence';

  @override
  String get fusionBreakdown => 'Fusion Breakdown';

  @override
  String get cvLabel => 'Cv (Visual)';

  @override
  String get csLabel => 'Cs (Soil Stress)';

  @override
  String get ccombinedLabel => 'Ccombined';

  @override
  String thresholdLabel(String theta) {
    return 'Threshold θ: $theta';
  }

  @override
  String get alertBadge => 'ALERT';

  @override
  String get normalBadge => 'NORMAL';

  @override
  String get watchBadge => 'WATCH';

  @override
  String get soilMoisture => 'Soil Moisture';

  @override
  String get waterLevel => 'Water Level';

  @override
  String get stressWarning => 'Stress';

  @override
  String get optimalStatus => 'Optimal';

  @override
  String get sourceEsp32 => 'ESP32';

  @override
  String get sourceSim => 'SIM';

  @override
  String get sourceNone => 'NONE';

  @override
  String get cycleInfo => 'Cycle Info';

  @override
  String get cycleIdLabel => 'Cycle ID';

  @override
  String get nodeLabel => 'Node';

  @override
  String get updatedLabel => 'Updated';

  @override
  String get clinicalGuidance => 'Field Guidance';

  @override
  String alertPrefix(String label) {
    return 'Alert: $label';
  }

  @override
  String get hotspotLabel => 'Hotspot';

  @override
  String get cameraFeedTitle => 'Camera Feed';

  @override
  String get liveStream => 'Live stream';

  @override
  String get snapshotView => 'Snapshot view';

  @override
  String get connectingDots => 'Connecting…';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get captureAnalyzeNow => 'Capture & Analyze Now';

  @override
  String get testPhotoGallery => 'Test Photo from Gallery';

  @override
  String get uploadingAnalyzing => 'Analyzing photo…';

  @override
  String get notConnected => 'Not connected';

  @override
  String get connectNodeFirst => 'Connect to the node first';

  @override
  String get noCameraSignal => 'No camera signal';

  @override
  String get checkNodeRetrying => 'Check the node is on, retrying…';

  @override
  String get cameraInfo => 'Camera Info';

  @override
  String get sourceLabel => 'Source';

  @override
  String get cameraLabel => 'Camera';

  @override
  String get lastFrameLabel => 'Last frame';

  @override
  String get simulatedFrames => 'Simulated frames';

  @override
  String get everyFiveSec => 'every 5 s';

  @override
  String fpsUnit(int fps) {
    return '$fps fps';
  }

  @override
  String secondsAgo(int sec) {
    return '${sec}s ago';
  }

  @override
  String minutesAgo(int min) {
    return '${min}m ago';
  }

  @override
  String hoursAgo(int hr) {
    return '${hr}h ago';
  }

  @override
  String get justNow => 'just now';

  @override
  String get never => 'never';

  @override
  String get alertFeedTitle => 'Alert Feed';

  @override
  String get filterAll => 'All';

  @override
  String get filterHigh => 'High';

  @override
  String get filterToday => 'Today';

  @override
  String get noAlertsToday => 'No alerts today';

  @override
  String get allCropsHealthy => 'All crops are healthy';

  @override
  String get speakAlert => 'Play voiceover';

  @override
  String get traceabilityLog => 'Traceability Log';

  @override
  String get exportLabel => 'Export';

  @override
  String get noLogsToExport => 'No logs to export';

  @override
  String get logExported => 'Log exported';

  @override
  String get noCyclesLogged =>
      'No cycles logged yet\nWaiting for FarmLens node';

  @override
  String logSummary(int count, int alerts, String ago) {
    return '$count cycles · $alerts alerts · Last $ago';
  }

  @override
  String get trendTitle => 'Moisture & Risk Trend';

  @override
  String get detectionDetails => 'Detection Details';

  @override
  String get cycleNotFound => 'Cycle not found';

  @override
  String get sectionDetection => 'Detection';

  @override
  String get sectionSensors => 'Sensors';

  @override
  String get sectionFusion => 'Fusion';

  @override
  String get sectionPredictions => 'Top Model Predictions';

  @override
  String get sectionTraceability => 'Traceability';

  @override
  String get classLabel => 'Class';

  @override
  String get diseaseScoreCv => 'Disease score (Cv)';

  @override
  String get alertLabel => 'Alert';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get moistureStress => 'Moisture Stress';

  @override
  String get waterStress => 'Water Stress';

  @override
  String get csScore => 'Cs Score';

  @override
  String get w1Current => 'w1 (current setting)';

  @override
  String get w2Current => 'w2 (current setting)';

  @override
  String get timestampLabel => 'Timestamp';

  @override
  String get noImageStored => 'No image stored for this cycle';

  @override
  String get pinchToZoom => 'Pinch to zoom';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAppearanceLanguage => 'Language & Appearance';

  @override
  String get languageLabel => 'Language';

  @override
  String get langEnglish => 'English';

  @override
  String get langArabic => 'العربية';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeLight => 'Field Light';

  @override
  String get themeDark => 'Showcase Dark';

  @override
  String get sectionVoiceover => 'Offline Voiceover';

  @override
  String get autoSpeakAlerts => 'Auto-speak alerts';

  @override
  String get autoSpeakSubtitle => 'Automatically reads guidance on new alerts';

  @override
  String get voiceSpeed => 'Voice speed';

  @override
  String get testArabicVoice => 'Test Arabic Voice';

  @override
  String get voiceoverPlay => 'Listen';

  @override
  String get voiceoverPause => 'Stop';

  @override
  String get voiceoverSourcePi => 'Pi Piper';

  @override
  String get voiceoverSourceAsset => 'Bundled';

  @override
  String get voiceoverSourceDevice => 'Device TTS';

  @override
  String get sectionNodeConnection => 'Node Connection';

  @override
  String get deviceLabel => 'Device';

  @override
  String get notConfigured => 'Not configured';

  @override
  String get change => 'Change';

  @override
  String get test => 'Test';

  @override
  String connectedToNode(String nodeId) {
    return 'Connected to node $nodeId';
  }

  @override
  String get nodeNotResponding => 'Node not responding';

  @override
  String get aiEngineLabel => 'AI Engine';

  @override
  String get cameraBackendLabel => 'Camera Backend';

  @override
  String get piperTtsLabel => 'Offline Piper TTS';

  @override
  String get available => 'Available';

  @override
  String get fallbackLocal => 'Phone fallback';

  @override
  String get sectionFusionWeights => 'Fusion Weights';

  @override
  String get visualWeightW1 => 'Visual weight (w1)';

  @override
  String soilWeightSummary(String w2) {
    return 'Soil weight (w2): $w2 (1 - w1)';
  }

  @override
  String get alertThresholdTheta => 'Alert threshold (θ)';

  @override
  String alertThresholdSummary(String theta) {
    return 'Alert fires when Ccombined > $theta';
  }

  @override
  String get cropTypeLabel => 'Crop Type';

  @override
  String get cropTomato => 'Tomato';

  @override
  String get cropStrawberry => 'Strawberry';

  @override
  String get cropMango => 'Mango';

  @override
  String get cropPepper => 'Pepper';

  @override
  String get cropGrape => 'Grape';

  @override
  String get cropOther => 'Other';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get settingsSaveFailed =>
      'Failed to save: node unreachable or API key rejected';

  @override
  String get sectionAbout => 'About';

  @override
  String get aboutVersion => 'FarmLens 0.2.0';

  @override
  String get aboutDescription =>
      'Crop health monitoring prototype. Offline edge vision, soil fusion, and Arabic voiceover.';

  @override
  String get aboutOrg => 'VINEX';

  @override
  String get clsNone => 'No Detection';

  @override
  String get clsUnknown => 'Potential Plant Condition';

  @override
  String get clsTomatoLateBlight => 'Tomato: Late Blight';

  @override
  String get clsTomatoEarlyBlight => 'Tomato: Early Blight';

  @override
  String get clsStrawberryLeafScorch => 'Strawberry: Leaf Scorch';

  @override
  String get clsPepperBacterialSpot => 'Pepper: Bacterial Spot';

  @override
  String get clsTomatoBacterialSpot => 'Tomato: Bacterial Spot';

  @override
  String get clsTomatoLeafMold => 'Tomato: Leaf Mold';

  @override
  String get clsTomatoSeptoriaLeafSpot => 'Tomato: Septoria Leaf Spot';

  @override
  String get clsTomatoSpiderMites => 'Tomato: Spider Mites';

  @override
  String get clsTomatoTargetSpot => 'Tomato: Target Spot';

  @override
  String get clsTomatoYellowLeafCurlVirus => 'Tomato: Yellow Leaf Curl Virus';

  @override
  String get clsTomatoMosaicVirus => 'Tomato: Mosaic Virus';

  @override
  String get clsTomatoHealthy => 'Tomato: Healthy';

  @override
  String get clsStrawberryHealthy => 'Strawberry: Healthy';

  @override
  String get clsPepperHealthy => 'Pepper: Healthy';

  @override
  String get clsGrapeBlackRot => 'Grape: Black Rot';

  @override
  String get clsGrapeEsca => 'Grape: Esca';

  @override
  String get clsGrapeLeafBlight => 'Grape: Leaf Blight';

  @override
  String get clsGrapeHealthy => 'Grape: Healthy';

  @override
  String get clsLeafHealthy => 'Leaf: Healthy';

  @override
  String get clsLeafChlorosis => 'Leaf: Chlorosis (Yellowing)';

  @override
  String get clsLeafNecrosis => 'Leaf: Necrosis';

  @override
  String get clsLeafSpotBlight => 'Leaf: Spot / Blight';

  @override
  String get aiModeMock => 'Mock';

  @override
  String get aiModeHeuristic => 'OpenCV Heuristic';

  @override
  String get aiModeTflite => 'TFLite Edge AI';

  @override
  String get aiModeAuto => 'Auto';

  @override
  String get diagCombinedStress => 'Combined Visual & Water Stress';

  @override
  String get diagBioticConcern => 'Visual / Foliar Concern';

  @override
  String get diagWaterStress => 'Soil Water Stress';

  @override
  String get diagReservoirLow => 'Water Tank Low';

  @override
  String get diagMonitorAlert => 'Monitor Threshold Exceeded';

  @override
  String get diagHealthy => 'Healthy Crop';
}
