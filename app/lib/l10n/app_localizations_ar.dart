// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'FarmLens';

  @override
  String get appTagline => 'نموذج ذكي لمراقبة صحة المحاصيل';

  @override
  String get navDashboard => 'الرئيسية';

  @override
  String get navCamera => 'الكاميرا';

  @override
  String get navAlerts => 'التنبيهات';

  @override
  String get navLog => 'السجل';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get splashSearching => 'جارٍ البحث عن عقدة FarmLens…';

  @override
  String get splashConnecting => 'جارٍ الاتصال بالعقدة…';

  @override
  String get findNodeTitle => 'ابحث عن العقدة تلقائياً (مُوصى به)';

  @override
  String get findNodeScanning => 'جارٍ فحص الشبكة المحلية…';

  @override
  String get findNodeSubtitle => 'يفحص شبكة واي فاي ونقطة اتصال الهاتف';

  @override
  String get scanEmptyHelp =>
      'لم يتم العثور على أي عقدة. شغّل نقطة اتصال الهاتف باسم FarmLens (كلمة المرور 00000000)، ثم شغّل الراسبيري باي وانتظر نحو دقيقة.';

  @override
  String get orEnterManually => 'أو أدخل العنوان يدوياً';

  @override
  String get manualConnection => 'الاتصال اليدوي';

  @override
  String get deviceHostLabel => 'عنوان IP أو اسم المضيف للعقدة';

  @override
  String deviceHostHint(String hostname) {
    return 'عنوان IP أو $hostname';
  }

  @override
  String get portLabel => 'المنفذ';

  @override
  String get portHelper => 'تعمل واجهة برمجة العقدة على المنفذ 8000';

  @override
  String get apiKeyLabel => 'مفتاح API (اختياري)';

  @override
  String get apiKeyHint => 'فقط إذا كان API_KEY مُفعّلاً على العقدة';

  @override
  String get connectButton => 'اتصال';

  @override
  String get connectArrow => 'اتصال ←';

  @override
  String get recentLabel => 'الأخيرة:';

  @override
  String get errInvalidIpv4 => 'أدخل عنوان IPv4 صحيحاً';

  @override
  String get errInvalidPort => 'أدخل منفذاً صحيحاً (1–65535)';

  @override
  String get errNoNodeFound =>
      'لم يتم العثور على العقدة. تأكد من تشغيل نقطة اتصال FarmLens بكلمة مرور 00000000 وتشغيل الجهاز ثم أعد المحاولة.';

  @override
  String get errSameNetwork => 'تأكد أن الهاتف والعقدة متصلان بنفس الشبكة';

  @override
  String errTimeout(int seconds) {
    return 'العقدة لا تستجيب بعد $seconds ثانية';
  }

  @override
  String errLocalReach(String host) {
    return 'تعذر الوصول إلى $host. تأكد من نفس الشبكة أو استخدم عنوان IP';
  }

  @override
  String get errGenericConnect => 'تعذر الاتصال بالجهاز';

  @override
  String get statusConnected => 'متصل';

  @override
  String get statusOffline => 'غير متصل';

  @override
  String get statusConnecting => 'جارٍ الاتصال بالعقدة…';

  @override
  String get nodeOfflineTitle => 'العقدة غير متصلة';

  @override
  String get nodeOfflineSubtitle => 'تعذر الوصول إلى عقدة FarmLens';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get refresh => 'تحديث';

  @override
  String get prototypeAiBadge => 'ذكاء اصطناعي أولي';

  @override
  String get scanNow => 'فحص فوري الآن';

  @override
  String get scanningNow => 'جارٍ الفحص…';

  @override
  String get scanComplete => 'اكتمل الفحص';

  @override
  String get scanFailed => 'فشل الفحص: تحقق من الاتصال بالعقدة';

  @override
  String get aiDetection => 'تشخيص الذكاء الاصطناعي';

  @override
  String get confidenceLabel => 'الثقة';

  @override
  String get fusionBreakdown => 'تفصيل الدمج الذكي';

  @override
  String get cvLabel => 'Cv (بصري)';

  @override
  String get csLabel => 'Cs (إجهاد التربة)';

  @override
  String get ccombinedLabel => 'الخطورة الكلية';

  @override
  String thresholdLabel(String theta) {
    return 'عتبة التنبيه θ: $theta';
  }

  @override
  String get alertBadge => 'تنبيه';

  @override
  String get normalBadge => 'طبيعي';

  @override
  String get watchBadge => 'مراقبة';

  @override
  String get soilMoisture => 'رطوبة التربة';

  @override
  String get waterLevel => 'مستوى المياه';

  @override
  String get stressWarning => 'إجهاد';

  @override
  String get optimalStatus => 'مناسب';

  @override
  String get sourceEsp32 => 'ESP32';

  @override
  String get sourceSim => 'محاكاة';

  @override
  String get sourceNone => 'غير متوفر';

  @override
  String get cycleInfo => 'معلومات الدورة';

  @override
  String get cycleIdLabel => 'معرّف الدورة';

  @override
  String get nodeLabel => 'العقدة';

  @override
  String get updatedLabel => 'آخر تحديث';

  @override
  String get clinicalGuidance => 'التوجيه الزراعي';

  @override
  String alertPrefix(String label) {
    return 'تنبيه: $label';
  }

  @override
  String get hotspotLabel => 'نقطة الاتصال';

  @override
  String get cameraFeedTitle => 'البث الحي للكاميرا';

  @override
  String get liveStream => 'بث مباشر';

  @override
  String get snapshotView => 'عرض اللقطات';

  @override
  String get connectingDots => 'جارٍ الاتصال…';

  @override
  String get reconnect => 'إعادة الاتصال';

  @override
  String get captureAnalyzeNow => 'التقاط وتحليل فوري';

  @override
  String get testPhotoGallery => 'اختبار صورة من المعرض';

  @override
  String get uploadingAnalyzing => 'جارٍ تحليل الصورة…';

  @override
  String get notConnected => 'غير متصل';

  @override
  String get connectNodeFirst => 'اتصل بالعقدة أولاً';

  @override
  String get noCameraSignal => 'لا توجد إشارة كاميرا';

  @override
  String get checkNodeRetrying => 'تأكد من تشغيل العقدة، جارٍ إعادة المحاولة…';

  @override
  String get cameraInfo => 'معلومات الكاميرا';

  @override
  String get sourceLabel => 'المصدر';

  @override
  String get cameraLabel => 'الكاميرا';

  @override
  String get lastFrameLabel => 'آخر إطار';

  @override
  String get simulatedFrames => 'إطارات محاكاة';

  @override
  String get everyFiveSec => 'كل 5 ثوانٍ';

  @override
  String fpsUnit(int fps) {
    return '$fps إطار/ث';
  }

  @override
  String secondsAgo(int sec) {
    return 'منذ $sec ث';
  }

  @override
  String minutesAgo(int min) {
    return 'منذ $min د';
  }

  @override
  String hoursAgo(int hr) {
    return 'منذ $hr س';
  }

  @override
  String get justNow => 'الآن';

  @override
  String get never => 'أبداً';

  @override
  String get alertFeedTitle => 'سجل التنبيهات';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterHigh => 'خطورة عالية';

  @override
  String get filterToday => 'اليوم';

  @override
  String get noAlertsToday => 'لا توجد تنبيهات اليوم';

  @override
  String get allCropsHealthy => 'جميع المحاصيل سليمة';

  @override
  String get speakAlert => 'تشغيل التوجيه الصوتي';

  @override
  String get traceabilityLog => 'سجل التتبع';

  @override
  String get exportLabel => 'تصدير';

  @override
  String get noLogsToExport => 'لا توجد سجلات للتصدير';

  @override
  String get logExported => 'تم تصدير السجل';

  @override
  String get noCyclesLogged =>
      'لا توجد دورات مسجلة بعد\nفي انتظار بيانات العقدة';

  @override
  String logSummary(int count, int alerts, String ago) {
    return '$count دورة · $alerts تنبيه · آخر تحديث $ago';
  }

  @override
  String get trendTitle => 'منحنى الرطوبة والخطورة';

  @override
  String get detectionDetails => 'تفاصيل التشخيص';

  @override
  String get cycleNotFound => 'لم يتم العثور على الدورة';

  @override
  String get sectionDetection => 'التشخيص';

  @override
  String get sectionSensors => 'المستشعرات';

  @override
  String get sectionFusion => 'نموذج الدمج';

  @override
  String get sectionPredictions => 'أعلى توقعات النموذج';

  @override
  String get sectionTraceability => 'التتبع';

  @override
  String get classLabel => 'الفئة';

  @override
  String get diseaseScoreCv => 'درجة الإصابة (Cv)';

  @override
  String get alertLabel => 'التنبيه';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get moistureStress => 'إجهاد الرطوبة';

  @override
  String get waterStress => 'نقص المياه';

  @override
  String get csScore => 'درجة الإجهاد Cs';

  @override
  String get w1Current => 'w1 (الإعداد الحالي)';

  @override
  String get w2Current => 'w2 (الإعداد الحالي)';

  @override
  String get timestampLabel => 'التوقيت';

  @override
  String get noImageStored => 'لا توجد صورة محفوظة لهذه الدورة';

  @override
  String get pinchToZoom => 'قرّب للتكبير';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get sectionAppearanceLanguage => 'اللغة والمظهر';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get langEnglish => 'English';

  @override
  String get langArabic => 'العربية';

  @override
  String get themeLabel => 'المظهر';

  @override
  String get themeLight => 'الوضع النهاري';

  @override
  String get themeDark => 'الوضع الداكن';

  @override
  String get sectionVoiceover => 'التوجيه الصوتي المحلي';

  @override
  String get autoSpeakAlerts => 'نطق التنبيهات تلقائياً';

  @override
  String get autoSpeakSubtitle => 'قراءة التوجيه تلقائياً عند ظهور تنبيه جديد';

  @override
  String get voiceSpeed => 'سرعة النطق';

  @override
  String get testArabicVoice => 'تجربة الصوت العربي';

  @override
  String get voiceoverPlay => 'استماع';

  @override
  String get voiceoverPause => 'إيقاف';

  @override
  String get voiceoverSourcePi => 'صوت العقدة';

  @override
  String get voiceoverSourceAsset => 'صوت مدمج';

  @override
  String get voiceoverSourceDevice => 'نطق الجهاز';

  @override
  String get sectionNodeConnection => 'الاتصال بالعقدة';

  @override
  String get deviceLabel => 'الجهاز';

  @override
  String get notConfigured => 'غير مُعد';

  @override
  String get change => 'تغيير';

  @override
  String get test => 'اختبار';

  @override
  String connectedToNode(String nodeId) {
    return 'متصل بالعقدة $nodeId';
  }

  @override
  String get nodeNotResponding => 'العقدة لا تستجيب';

  @override
  String get aiEngineLabel => 'محرك الذكاء الاصطناعي';

  @override
  String get cameraBackendLabel => 'الكاميرا';

  @override
  String get piperTtsLabel => 'نطق Piper المحلي';

  @override
  String get available => 'متاح';

  @override
  String get fallbackLocal => 'بديل الهاتف';

  @override
  String get sectionFusionWeights => 'أوزان الدمج';

  @override
  String get visualWeightW1 => 'الوزن البصري (w1)';

  @override
  String soilWeightSummary(String w2) {
    return 'وزن التربة (w2): $w2 (1 - w1)';
  }

  @override
  String get alertThresholdTheta => 'عتبة التنبيه (θ)';

  @override
  String alertThresholdSummary(String theta) {
    return 'ينطلق التنبيه عندما تتجاوز Ccombined قيمة $theta';
  }

  @override
  String get cropTypeLabel => 'نوع المحصول';

  @override
  String get cropTomato => 'طماطم';

  @override
  String get cropStrawberry => 'فراولة';

  @override
  String get cropMango => 'مانجو';

  @override
  String get cropPepper => 'فلفل';

  @override
  String get cropGrape => 'عنب';

  @override
  String get cropOther => 'أخرى';

  @override
  String get settingsSaved => 'تم حفظ الإعدادات';

  @override
  String get settingsSaveFailed => 'فشل الحفظ: تعذر الوصول أو مفتاح API مرفوض';

  @override
  String get sectionAbout => 'حول التطبيق';

  @override
  String get aboutVersion => 'FarmLens 0.2.0';

  @override
  String get aboutDescription =>
      'نموذج مراقبة صحة المحاصيل دون إنترنت عبر الرؤية الحاسوبية ودمج حساسات التربة والتوجيه الصوتي العربي.';

  @override
  String get aboutOrg => 'VINEX';

  @override
  String get clsNone => 'لا يوجد اكتشاف';

  @override
  String get clsUnknown => 'حالة نباتية محتملة';

  @override
  String get clsTomatoLateBlight => 'الطماطم: اللفحة المتأخرة';

  @override
  String get clsTomatoEarlyBlight => 'الطماطم: اللفحة المبكرة';

  @override
  String get clsStrawberryLeafScorch => 'الفراولة: احتراق الأوراق';

  @override
  String get clsPepperBacterialSpot => 'الفلفل: التبقع البكتيري';

  @override
  String get clsTomatoBacterialSpot => 'الطماطم: التبقع البكتيري';

  @override
  String get clsTomatoLeafMold => 'الطماطم: عفن الأوراق';

  @override
  String get clsTomatoSeptoriaLeafSpot => 'الطماطم: تبقع سبتوريا';

  @override
  String get clsTomatoSpiderMites => 'الطماطم: العنكبوت الأحمر';

  @override
  String get clsTomatoTargetSpot => 'الطماطم: التبقع الحلقي';

  @override
  String get clsTomatoYellowLeafCurlVirus =>
      'الطماطم: فيروس تجعد واصفرار الأوراق';

  @override
  String get clsTomatoMosaicVirus => 'الطماطم: فيروس التبرقش';

  @override
  String get clsTomatoHealthy => 'الطماطم: سليمة';

  @override
  String get clsStrawberryHealthy => 'الفراولة: سليمة';

  @override
  String get clsPepperHealthy => 'الفلفل: سليم';

  @override
  String get clsGrapeBlackRot => 'العنب: العفن الأسود';

  @override
  String get clsGrapeEsca => 'العنب: مرض إسكا';

  @override
  String get clsGrapeLeafBlight => 'العنب: لفحة الأوراق';

  @override
  String get clsGrapeHealthy => 'العنب: سليم';

  @override
  String get clsLeafHealthy => 'الأوراق: سليمة';

  @override
  String get clsLeafChlorosis => 'الأوراق: اصفرار';

  @override
  String get clsLeafNecrosis => 'الأوراق: نخر وتلف';

  @override
  String get clsLeafSpotBlight => 'الأوراق: بقع وتلف';

  @override
  String get aiModeMock => 'محاكاة';

  @override
  String get aiModeHeuristic => 'تحليل OpenCV';

  @override
  String get aiModeTflite => 'نموذج TFLite';

  @override
  String get aiModeAuto => 'تلقائي';

  @override
  String get diagCombinedStress => 'إجهاد بصري ومائي مزدوج';

  @override
  String get diagBioticConcern => 'مؤشر إصابة في الأوراق';

  @override
  String get diagWaterStress => 'إجهاد مائي في التربة';

  @override
  String get diagReservoirLow => 'انخفاض خزان المياه';

  @override
  String get diagMonitorAlert => 'تجاوز عتبة المتابعة';

  @override
  String get diagHealthy => 'حالة المحصول سليمة';
}
