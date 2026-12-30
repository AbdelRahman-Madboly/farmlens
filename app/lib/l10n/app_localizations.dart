import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FarmLens'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Crop health monitoring prototype'**
  String get appTagline;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get navCamera;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navLog.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get navLog;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @splashSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for your FarmLens node…'**
  String get splashSearching;

  /// No description provided for @splashConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to your node…'**
  String get splashConnecting;

  /// No description provided for @findNodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Find my node (recommended)'**
  String get findNodeTitle;

  /// No description provided for @findNodeScanning.
  ///
  /// In en, this message translates to:
  /// **'Searching local network…'**
  String get findNodeScanning;

  /// No description provided for @findNodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Looks on this phone\'s Wi-Fi and hotspot'**
  String get findNodeSubtitle;

  /// No description provided for @scanEmptyHelp.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Turn on the phone hotspot named FarmLens (password 00000000), power the Pi and wait about a minute for it to join.'**
  String get scanEmptyHelp;

  /// No description provided for @orEnterManually.
  ///
  /// In en, this message translates to:
  /// **'or enter manually'**
  String get orEnterManually;

  /// No description provided for @manualConnection.
  ///
  /// In en, this message translates to:
  /// **'Manual Connection'**
  String get manualConnection;

  /// No description provided for @deviceHostLabel.
  ///
  /// In en, this message translates to:
  /// **'Device IP Address or Hostname'**
  String get deviceHostLabel;

  /// No description provided for @deviceHostHint.
  ///
  /// In en, this message translates to:
  /// **'Node IP address or {hostname}'**
  String deviceHostHint(String hostname);

  /// No description provided for @portLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get portLabel;

  /// No description provided for @portHelper.
  ///
  /// In en, this message translates to:
  /// **'The Raspberry Pi node serves the API on port 8000'**
  String get portHelper;

  /// No description provided for @apiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API key (optional)'**
  String get apiKeyLabel;

  /// No description provided for @apiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Only if API_KEY is set on the node'**
  String get apiKeyHint;

  /// No description provided for @connectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectButton;

  /// No description provided for @connectArrow.
  ///
  /// In en, this message translates to:
  /// **'Connect →'**
  String get connectArrow;

  /// No description provided for @recentLabel.
  ///
  /// In en, this message translates to:
  /// **'Recent:'**
  String get recentLabel;

  /// No description provided for @errInvalidIpv4.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid IPv4 address'**
  String get errInvalidIpv4;

  /// No description provided for @errInvalidPort.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid port (1–65535)'**
  String get errInvalidPort;

  /// No description provided for @errNoNodeFound.
  ///
  /// In en, this message translates to:
  /// **'No node found. Check the hotspot is named FarmLens with password 00000000 and the Pi is powered on, then try again.'**
  String get errNoNodeFound;

  /// No description provided for @errSameNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check the phone and the node are on the same network'**
  String get errSameNetwork;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'Node not responding after {seconds} seconds'**
  String errTimeout(int seconds);

  /// No description provided for @errLocalReach.
  ///
  /// In en, this message translates to:
  /// **'Could not reach {host}. Check the node is on the same network, or use its IP address'**
  String errLocalReach(String host);

  /// No description provided for @errGenericConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to device'**
  String get errGenericConnect;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to node…'**
  String get statusConnecting;

  /// No description provided for @nodeOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Node offline'**
  String get nodeOfflineTitle;

  /// No description provided for @nodeOfflineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the FarmLens node'**
  String get nodeOfflineSubtitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @prototypeAiBadge.
  ///
  /// In en, this message translates to:
  /// **'Prototype AI'**
  String get prototypeAiBadge;

  /// No description provided for @scanNow.
  ///
  /// In en, this message translates to:
  /// **'Scan Now'**
  String get scanNow;

  /// No description provided for @scanningNow.
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get scanningNow;

  /// No description provided for @scanComplete.
  ///
  /// In en, this message translates to:
  /// **'Scan completed'**
  String get scanComplete;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'Scan failed: check node connection'**
  String get scanFailed;

  /// No description provided for @aiDetection.
  ///
  /// In en, this message translates to:
  /// **'AI Detection'**
  String get aiDetection;

  /// No description provided for @confidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidenceLabel;

  /// No description provided for @fusionBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Fusion Breakdown'**
  String get fusionBreakdown;

  /// No description provided for @cvLabel.
  ///
  /// In en, this message translates to:
  /// **'Cv (Visual)'**
  String get cvLabel;

  /// No description provided for @csLabel.
  ///
  /// In en, this message translates to:
  /// **'Cs (Soil Stress)'**
  String get csLabel;

  /// No description provided for @ccombinedLabel.
  ///
  /// In en, this message translates to:
  /// **'Ccombined'**
  String get ccombinedLabel;

  /// No description provided for @thresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Threshold θ: {theta}'**
  String thresholdLabel(String theta);

  /// No description provided for @alertBadge.
  ///
  /// In en, this message translates to:
  /// **'ALERT'**
  String get alertBadge;

  /// No description provided for @normalBadge.
  ///
  /// In en, this message translates to:
  /// **'NORMAL'**
  String get normalBadge;

  /// No description provided for @watchBadge.
  ///
  /// In en, this message translates to:
  /// **'WATCH'**
  String get watchBadge;

  /// No description provided for @soilMoisture.
  ///
  /// In en, this message translates to:
  /// **'Soil Moisture'**
  String get soilMoisture;

  /// No description provided for @waterLevel.
  ///
  /// In en, this message translates to:
  /// **'Water Level'**
  String get waterLevel;

  /// No description provided for @stressWarning.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get stressWarning;

  /// No description provided for @optimalStatus.
  ///
  /// In en, this message translates to:
  /// **'Optimal'**
  String get optimalStatus;

  /// No description provided for @sourceEsp32.
  ///
  /// In en, this message translates to:
  /// **'ESP32'**
  String get sourceEsp32;

  /// No description provided for @sourceSim.
  ///
  /// In en, this message translates to:
  /// **'SIM'**
  String get sourceSim;

  /// No description provided for @sourceNone.
  ///
  /// In en, this message translates to:
  /// **'NONE'**
  String get sourceNone;

  /// No description provided for @cycleInfo.
  ///
  /// In en, this message translates to:
  /// **'Cycle Info'**
  String get cycleInfo;

  /// No description provided for @cycleIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Cycle ID'**
  String get cycleIdLabel;

  /// No description provided for @nodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Node'**
  String get nodeLabel;

  /// No description provided for @updatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updatedLabel;

  /// No description provided for @clinicalGuidance.
  ///
  /// In en, this message translates to:
  /// **'Field Guidance'**
  String get clinicalGuidance;

  /// No description provided for @alertPrefix.
  ///
  /// In en, this message translates to:
  /// **'Alert: {label}'**
  String alertPrefix(String label);

  /// No description provided for @hotspotLabel.
  ///
  /// In en, this message translates to:
  /// **'Hotspot'**
  String get hotspotLabel;

  /// No description provided for @cameraFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera Feed'**
  String get cameraFeedTitle;

  /// No description provided for @liveStream.
  ///
  /// In en, this message translates to:
  /// **'Live stream'**
  String get liveStream;

  /// No description provided for @snapshotView.
  ///
  /// In en, this message translates to:
  /// **'Snapshot view'**
  String get snapshotView;

  /// No description provided for @connectingDots.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connectingDots;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @captureAnalyzeNow.
  ///
  /// In en, this message translates to:
  /// **'Capture & Analyze Now'**
  String get captureAnalyzeNow;

  /// No description provided for @testPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Test Photo from Gallery'**
  String get testPhotoGallery;

  /// No description provided for @uploadingAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing photo…'**
  String get uploadingAnalyzing;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @connectNodeFirst.
  ///
  /// In en, this message translates to:
  /// **'Connect to the node first'**
  String get connectNodeFirst;

  /// No description provided for @noCameraSignal.
  ///
  /// In en, this message translates to:
  /// **'No camera signal'**
  String get noCameraSignal;

  /// No description provided for @checkNodeRetrying.
  ///
  /// In en, this message translates to:
  /// **'Check the node is on, retrying…'**
  String get checkNodeRetrying;

  /// No description provided for @cameraInfo.
  ///
  /// In en, this message translates to:
  /// **'Camera Info'**
  String get cameraInfo;

  /// No description provided for @sourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get sourceLabel;

  /// No description provided for @cameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraLabel;

  /// No description provided for @lastFrameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last frame'**
  String get lastFrameLabel;

  /// No description provided for @simulatedFrames.
  ///
  /// In en, this message translates to:
  /// **'Simulated frames'**
  String get simulatedFrames;

  /// No description provided for @everyFiveSec.
  ///
  /// In en, this message translates to:
  /// **'every 5 s'**
  String get everyFiveSec;

  /// No description provided for @fpsUnit.
  ///
  /// In en, this message translates to:
  /// **'{fps} fps'**
  String fpsUnit(int fps);

  /// No description provided for @secondsAgo.
  ///
  /// In en, this message translates to:
  /// **'{sec}s ago'**
  String secondsAgo(int sec);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{min}m ago'**
  String minutesAgo(int min);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hr}h ago'**
  String hoursAgo(int hr);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get never;

  /// No description provided for @alertFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Alert Feed'**
  String get alertFeedTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get filterHigh;

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @noAlertsToday.
  ///
  /// In en, this message translates to:
  /// **'No alerts today'**
  String get noAlertsToday;

  /// No description provided for @allCropsHealthy.
  ///
  /// In en, this message translates to:
  /// **'All crops are healthy'**
  String get allCropsHealthy;

  /// No description provided for @speakAlert.
  ///
  /// In en, this message translates to:
  /// **'Play voiceover'**
  String get speakAlert;

  /// No description provided for @traceabilityLog.
  ///
  /// In en, this message translates to:
  /// **'Traceability Log'**
  String get traceabilityLog;

  /// No description provided for @exportLabel.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportLabel;

  /// No description provided for @noLogsToExport.
  ///
  /// In en, this message translates to:
  /// **'No logs to export'**
  String get noLogsToExport;

  /// No description provided for @logExported.
  ///
  /// In en, this message translates to:
  /// **'Log exported'**
  String get logExported;

  /// No description provided for @noCyclesLogged.
  ///
  /// In en, this message translates to:
  /// **'No cycles logged yet\nWaiting for FarmLens node'**
  String get noCyclesLogged;

  /// No description provided for @logSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} cycles · {alerts} alerts · Last {ago}'**
  String logSummary(int count, int alerts, String ago);

  /// No description provided for @trendTitle.
  ///
  /// In en, this message translates to:
  /// **'Moisture & Risk Trend'**
  String get trendTitle;

  /// No description provided for @detectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Detection Details'**
  String get detectionDetails;

  /// No description provided for @cycleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Cycle not found'**
  String get cycleNotFound;

  /// No description provided for @sectionDetection.
  ///
  /// In en, this message translates to:
  /// **'Detection'**
  String get sectionDetection;

  /// No description provided for @sectionSensors.
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get sectionSensors;

  /// No description provided for @sectionFusion.
  ///
  /// In en, this message translates to:
  /// **'Fusion'**
  String get sectionFusion;

  /// No description provided for @sectionPredictions.
  ///
  /// In en, this message translates to:
  /// **'Top Model Predictions'**
  String get sectionPredictions;

  /// No description provided for @sectionTraceability.
  ///
  /// In en, this message translates to:
  /// **'Traceability'**
  String get sectionTraceability;

  /// No description provided for @classLabel.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classLabel;

  /// No description provided for @diseaseScoreCv.
  ///
  /// In en, this message translates to:
  /// **'Disease score (Cv)'**
  String get diseaseScoreCv;

  /// No description provided for @alertLabel.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alertLabel;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @moistureStress.
  ///
  /// In en, this message translates to:
  /// **'Moisture Stress'**
  String get moistureStress;

  /// No description provided for @waterStress.
  ///
  /// In en, this message translates to:
  /// **'Water Stress'**
  String get waterStress;

  /// No description provided for @csScore.
  ///
  /// In en, this message translates to:
  /// **'Cs Score'**
  String get csScore;

  /// No description provided for @w1Current.
  ///
  /// In en, this message translates to:
  /// **'w1 (current setting)'**
  String get w1Current;

  /// No description provided for @w2Current.
  ///
  /// In en, this message translates to:
  /// **'w2 (current setting)'**
  String get w2Current;

  /// No description provided for @timestampLabel.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get timestampLabel;

  /// No description provided for @noImageStored.
  ///
  /// In en, this message translates to:
  /// **'No image stored for this cycle'**
  String get noImageStored;

  /// No description provided for @pinchToZoom.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom'**
  String get pinchToZoom;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionAppearanceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language & Appearance'**
  String get sectionAppearanceLanguage;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get langArabic;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Field Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Showcase Dark'**
  String get themeDark;

  /// No description provided for @sectionVoiceover.
  ///
  /// In en, this message translates to:
  /// **'Offline Voiceover'**
  String get sectionVoiceover;

  /// No description provided for @autoSpeakAlerts.
  ///
  /// In en, this message translates to:
  /// **'Auto-speak alerts'**
  String get autoSpeakAlerts;

  /// No description provided for @autoSpeakSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically reads guidance on new alerts'**
  String get autoSpeakSubtitle;

  /// No description provided for @voiceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Voice speed'**
  String get voiceSpeed;

  /// No description provided for @testArabicVoice.
  ///
  /// In en, this message translates to:
  /// **'Test Arabic Voice'**
  String get testArabicVoice;

  /// No description provided for @voiceoverPlay.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get voiceoverPlay;

  /// No description provided for @voiceoverPause.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get voiceoverPause;

  /// No description provided for @voiceoverSourcePi.
  ///
  /// In en, this message translates to:
  /// **'Pi Piper'**
  String get voiceoverSourcePi;

  /// No description provided for @voiceoverSourceAsset.
  ///
  /// In en, this message translates to:
  /// **'Bundled'**
  String get voiceoverSourceAsset;

  /// No description provided for @voiceoverSourceDevice.
  ///
  /// In en, this message translates to:
  /// **'Device TTS'**
  String get voiceoverSourceDevice;

  /// No description provided for @sectionNodeConnection.
  ///
  /// In en, this message translates to:
  /// **'Node Connection'**
  String get sectionNodeConnection;

  /// No description provided for @deviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceLabel;

  /// No description provided for @notConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get notConfigured;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get test;

  /// No description provided for @connectedToNode.
  ///
  /// In en, this message translates to:
  /// **'Connected to node {nodeId}'**
  String connectedToNode(String nodeId);

  /// No description provided for @nodeNotResponding.
  ///
  /// In en, this message translates to:
  /// **'Node not responding'**
  String get nodeNotResponding;

  /// No description provided for @aiEngineLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Engine'**
  String get aiEngineLabel;

  /// No description provided for @cameraBackendLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera Backend'**
  String get cameraBackendLabel;

  /// No description provided for @piperTtsLabel.
  ///
  /// In en, this message translates to:
  /// **'Offline Piper TTS'**
  String get piperTtsLabel;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @fallbackLocal.
  ///
  /// In en, this message translates to:
  /// **'Phone fallback'**
  String get fallbackLocal;

  /// No description provided for @sectionFusionWeights.
  ///
  /// In en, this message translates to:
  /// **'Fusion Weights'**
  String get sectionFusionWeights;

  /// No description provided for @visualWeightW1.
  ///
  /// In en, this message translates to:
  /// **'Visual weight (w1)'**
  String get visualWeightW1;

  /// No description provided for @soilWeightSummary.
  ///
  /// In en, this message translates to:
  /// **'Soil weight (w2): {w2} (1 - w1)'**
  String soilWeightSummary(String w2);

  /// No description provided for @alertThresholdTheta.
  ///
  /// In en, this message translates to:
  /// **'Alert threshold (θ)'**
  String get alertThresholdTheta;

  /// No description provided for @alertThresholdSummary.
  ///
  /// In en, this message translates to:
  /// **'Alert fires when Ccombined > {theta}'**
  String alertThresholdSummary(String theta);

  /// No description provided for @cropTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Crop Type'**
  String get cropTypeLabel;

  /// No description provided for @cropTomato.
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get cropTomato;

  /// No description provided for @cropStrawberry.
  ///
  /// In en, this message translates to:
  /// **'Strawberry'**
  String get cropStrawberry;

  /// No description provided for @cropMango.
  ///
  /// In en, this message translates to:
  /// **'Mango'**
  String get cropMango;

  /// No description provided for @cropPepper.
  ///
  /// In en, this message translates to:
  /// **'Pepper'**
  String get cropPepper;

  /// No description provided for @cropGrape.
  ///
  /// In en, this message translates to:
  /// **'Grape'**
  String get cropGrape;

  /// No description provided for @cropOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cropOther;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: node unreachable or API key rejected'**
  String get settingsSaveFailed;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'FarmLens 0.2.0'**
  String get aboutVersion;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Crop health monitoring prototype. Offline edge vision, soil fusion, and Arabic voiceover.'**
  String get aboutDescription;

  /// No description provided for @aboutOrg.
  ///
  /// In en, this message translates to:
  /// **'VINEX'**
  String get aboutOrg;

  /// No description provided for @clsNone.
  ///
  /// In en, this message translates to:
  /// **'No Detection'**
  String get clsNone;

  /// No description provided for @clsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Potential Plant Condition'**
  String get clsUnknown;

  /// No description provided for @clsTomatoLateBlight.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Late Blight'**
  String get clsTomatoLateBlight;

  /// No description provided for @clsTomatoEarlyBlight.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Early Blight'**
  String get clsTomatoEarlyBlight;

  /// No description provided for @clsStrawberryLeafScorch.
  ///
  /// In en, this message translates to:
  /// **'Strawberry: Leaf Scorch'**
  String get clsStrawberryLeafScorch;

  /// No description provided for @clsPepperBacterialSpot.
  ///
  /// In en, this message translates to:
  /// **'Pepper: Bacterial Spot'**
  String get clsPepperBacterialSpot;

  /// No description provided for @clsTomatoBacterialSpot.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Bacterial Spot'**
  String get clsTomatoBacterialSpot;

  /// No description provided for @clsTomatoLeafMold.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Leaf Mold'**
  String get clsTomatoLeafMold;

  /// No description provided for @clsTomatoSeptoriaLeafSpot.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Septoria Leaf Spot'**
  String get clsTomatoSeptoriaLeafSpot;

  /// No description provided for @clsTomatoSpiderMites.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Spider Mites'**
  String get clsTomatoSpiderMites;

  /// No description provided for @clsTomatoTargetSpot.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Target Spot'**
  String get clsTomatoTargetSpot;

  /// No description provided for @clsTomatoYellowLeafCurlVirus.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Yellow Leaf Curl Virus'**
  String get clsTomatoYellowLeafCurlVirus;

  /// No description provided for @clsTomatoMosaicVirus.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Mosaic Virus'**
  String get clsTomatoMosaicVirus;

  /// No description provided for @clsTomatoHealthy.
  ///
  /// In en, this message translates to:
  /// **'Tomato: Healthy'**
  String get clsTomatoHealthy;

  /// No description provided for @clsStrawberryHealthy.
  ///
  /// In en, this message translates to:
  /// **'Strawberry: Healthy'**
  String get clsStrawberryHealthy;

  /// No description provided for @clsPepperHealthy.
  ///
  /// In en, this message translates to:
  /// **'Pepper: Healthy'**
  String get clsPepperHealthy;

  /// No description provided for @clsGrapeBlackRot.
  ///
  /// In en, this message translates to:
  /// **'Grape: Black Rot'**
  String get clsGrapeBlackRot;

  /// No description provided for @clsGrapeEsca.
  ///
  /// In en, this message translates to:
  /// **'Grape: Esca'**
  String get clsGrapeEsca;

  /// No description provided for @clsGrapeLeafBlight.
  ///
  /// In en, this message translates to:
  /// **'Grape: Leaf Blight'**
  String get clsGrapeLeafBlight;

  /// No description provided for @clsGrapeHealthy.
  ///
  /// In en, this message translates to:
  /// **'Grape: Healthy'**
  String get clsGrapeHealthy;

  /// No description provided for @clsLeafHealthy.
  ///
  /// In en, this message translates to:
  /// **'Leaf: Healthy'**
  String get clsLeafHealthy;

  /// No description provided for @clsLeafChlorosis.
  ///
  /// In en, this message translates to:
  /// **'Leaf: Chlorosis (Yellowing)'**
  String get clsLeafChlorosis;

  /// No description provided for @clsLeafNecrosis.
  ///
  /// In en, this message translates to:
  /// **'Leaf: Necrosis'**
  String get clsLeafNecrosis;

  /// No description provided for @clsLeafSpotBlight.
  ///
  /// In en, this message translates to:
  /// **'Leaf: Spot / Blight'**
  String get clsLeafSpotBlight;

  /// No description provided for @aiModeMock.
  ///
  /// In en, this message translates to:
  /// **'Mock'**
  String get aiModeMock;

  /// No description provided for @aiModeHeuristic.
  ///
  /// In en, this message translates to:
  /// **'OpenCV Heuristic'**
  String get aiModeHeuristic;

  /// No description provided for @aiModeTflite.
  ///
  /// In en, this message translates to:
  /// **'TFLite Edge AI'**
  String get aiModeTflite;

  /// No description provided for @aiModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get aiModeAuto;

  /// No description provided for @diagCombinedStress.
  ///
  /// In en, this message translates to:
  /// **'Combined Visual & Water Stress'**
  String get diagCombinedStress;

  /// No description provided for @diagBioticConcern.
  ///
  /// In en, this message translates to:
  /// **'Visual / Foliar Concern'**
  String get diagBioticConcern;

  /// No description provided for @diagWaterStress.
  ///
  /// In en, this message translates to:
  /// **'Soil Water Stress'**
  String get diagWaterStress;

  /// No description provided for @diagReservoirLow.
  ///
  /// In en, this message translates to:
  /// **'Water Tank Low'**
  String get diagReservoirLow;

  /// No description provided for @diagMonitorAlert.
  ///
  /// In en, this message translates to:
  /// **'Monitor Threshold Exceeded'**
  String get diagMonitorAlert;

  /// No description provided for @diagHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy Crop'**
  String get diagHealthy;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
