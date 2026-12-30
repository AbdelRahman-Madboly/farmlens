import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/disease_l10n.dart';
import '../models/live_data.dart';
import '../providers/connection_provider.dart';
import '../providers/live_provider.dart';
import '../providers/log_provider.dart';
import '../providers/settings_provider.dart';
import '../services/mjpeg_stream.dart';
import '../theme.dart';
import '../widgets/voiceover_bar.dart';

/// Live camera view. Plays the node's MJPEG stream (/api/stream) and falls
/// back to a snapshot every 5 s for nodes without one, plus instant scan and
/// gallery photo testing.
class CameraScreen extends StatefulWidget {
  const CameraScreen({
    super.key,
    this.active = true,
    this.frames,
    this.pickImageBytes,
  });

  final bool active;

  /// Injected in tests in place of the network stream.
  final Stream<Uint8List> Function(Uri url)? frames;

  /// Optional image picker override for tests.
  final Future<Uint8List?> Function()? pickImageBytes;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

enum _FeedMode { stream, snapshot }

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  static const _snapshotInterval = Duration(seconds: 5);
  static const _retryDelay = Duration(seconds: 3);

  _FeedMode _mode = _FeedMode.stream;
  StreamSubscription<Uint8List>? _sub;
  Timer? _retryTimer;
  Timer? _snapshotTimer;
  bool _foreground = true;

  Uint8List? _frame;
  DateTime? _lastFrameTime;
  int _streamFailures = 0;
  bool _gotFrameThisStream = false;

  int _framesThisSecond = 0;
  int _fps = 0;
  Timer? _fpsTimer;

  String _snapshotKey = '';
  bool _uploading = false;
  LiveData? _lastScanResult;

  bool get _shouldRun => widget.active && _foreground;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fpsTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _fps = _framesThisSecond;
        _framesThisSecond = 0;
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(CameraScreen old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  String get _baseUrl =>
      Provider.of<SettingsProvider>(context, listen: false).deviceBaseUrl;

  void _sync() {
    if (!mounted) return;
    _stopFeed();
    if (!_shouldRun || _baseUrl.isEmpty) return;
    if (_mode == _FeedMode.stream) {
      _startStream();
    } else {
      _refreshSnapshot();
      _snapshotTimer =
          Timer.periodic(_snapshotInterval, (_) => _refreshSnapshot());
    }
  }

  void _startStream() {
    final url = Uri.parse('$_baseUrl/api/stream');
    final source = widget.frames?.call(url) ?? mjpegFrames(url);
    _gotFrameThisStream = false;
    _sub = source.listen(
      (frame) {
        if (!mounted) return;
        _streamFailures = 0;
        _gotFrameThisStream = true;
        _framesThisSecond++;
        setState(() {
          _frame = frame;
          _lastFrameTime = DateTime.now();
        });
      },
      onError: (_) => _onStreamEnded(),
      onDone: _onStreamEnded,
      cancelOnError: true,
    );
  }

  void _onStreamEnded() {
    _sub = null;
    if (!mounted || !_shouldRun) return;
    if (!_gotFrameThisStream) _streamFailures++;
    if (_streamFailures >= 3) {
      setState(() => _mode = _FeedMode.snapshot);
      _sync();
      return;
    }
    setState(() {});
    _retryTimer = Timer(_retryDelay, _sync);
  }

  void _refreshSnapshot() {
    if (!mounted) return;
    setState(
        () => _snapshotKey = DateTime.now().millisecondsSinceEpoch.toString());
  }

  void _stopFeed() {
    _sub?.cancel();
    _sub = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _snapshotTimer?.cancel();
    _snapshotTimer = null;
  }

  void _restart() {
    _streamFailures = 0;
    setState(() => _mode = _FeedMode.stream);
    _sync();
  }

  Future<void> _captureAndAnalyze() async {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final live = Provider.of<LiveProvider>(context, listen: false);
    final logs = Provider.of<LogProvider>(context, listen: false);

    final result = await live.scanNow(settings.api());
    if (!mounted) return;
    if (result != null) {
      setState(() => _lastScanResult = result);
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

  Future<void> _pickAndAnalyzePhoto() async {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final live = Provider.of<LiveProvider>(context, listen: false);
    final logs = Provider.of<LogProvider>(context, listen: false);

    Uint8List? bytes;
    String filename = 'gallery_leaf.jpg';
    if (widget.pickImageBytes != null) {
      bytes = await widget.pickImageBytes!();
    } else {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 88,
      );
      if (picked != null) {
        bytes = await picked.readAsBytes();
        filename = picked.name;
      }
    }
    if (bytes == null || !mounted) return;

    setState(() => _uploading = true);
    final result = await live.uploadScan(
      settings.api(),
      bytes,
      filename: filename,
    );
    if (!mounted) return;
    setState(() {
      _uploading = false;
      if (result != null) _lastScanResult = result;
    });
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopFeed();
    _fpsTimer?.cancel();
    super.dispose();
  }

  bool get _live =>
      _lastFrameTime != null &&
      DateTime.now().difference(_lastFrameTime!) < const Duration(seconds: 10);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = context.watch<SettingsProvider>();
    final liveProvider = context.watch<LiveProvider>();
    final baseUrl = settings.deviceBaseUrl;
    final status = context.watch<ConnectionProvider>().nodeStatus;
    final nodeId = status?.nodeId.isNotEmpty == true ? status!.nodeId : l10n.nodeLabel;
    final backend = status?.cameraBackend ?? '';
    final streaming = _mode == _FeedMode.stream;
    final latest = _lastScanResult ?? liveProvider.latest;
    final aiMode = latest.aiMode.isNotEmpty
        ? latest.aiMode
        : (status?.aiMode ?? 'mock');

    final statusText = !_live
        ? '$nodeId · ${l10n.connectingDots}'
        : streaming
            ? '$nodeId · ${l10n.liveStream}'
            : '$nodeId · ${l10n.snapshotView}';
    final rightText = !_live
        ? ''
        : streaming
            ? l10n.fpsUnit(_fps)
            : l10n.everyFiveSec;

    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(0, 8, 0, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 8),
                child: Row(
                  children: [
                    Icon(Icons.videocam_outlined, color: p.primary, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.cameraFeedTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.refresh_rounded, color: p.textSecondary),
                      onPressed: _restart,
                      tooltip: l10n.reconnect,
                    ),
                  ],
                ),
              ),

              // ── Edge-to-edge styled MJPEG feed with HUD ────────
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        baseUrl.isEmpty
                            ? const _NoConnection()
                            : !_shouldRun && _frame == null
                                ? const _Paused()
                                : streaming
                                    ? (_frame == null
                                        ? (_sub == null && _streamFailures > 0
                                            ? const _NoSignal()
                                            : _Loading(color: p.primary))
                                        : Image.memory(
                                            _frame!,
                                            key: const Key('camera-frame'),
                                            fit: BoxFit.cover,
                                            gaplessPlayback: true,
                                          ))
                                    : _snapshotImage(baseUrl),

                        // Top HUD bar
                        PositionedDirectional(
                          top: 10,
                          start: 10,
                          end: 10,
                          child: Row(
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsetsDirectional.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(145),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _live
                                              ? p.accent
                                              : Colors.white54,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          statusText,
                                          key: const Key('camera-status'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (rightText.isNotEmpty)
                                Container(
                                  padding: const EdgeInsetsDirectional.symmetric(
                                      horizontal: 8, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(145),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      rightText,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        // Bottom HUD pill: AI mode + latest detection
                        PositionedDirectional(
                          bottom: 10,
                          start: 10,
                          end: 10,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _HudPill(
                                icon: Icons.psychology_outlined,
                                label: localizeAiMode(l10n, aiMode),
                              ),
                              if (latest.detectionClass.isNotEmpty)
                                _HudPill(
                                  icon: Icons.eco_outlined,
                                  label: localizeDetectionClass(
                                      l10n, latest.detectionClass),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ── Instant Action Buttons ──────────────────────────
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed:
                            (liveProvider.isScanning || baseUrl.isEmpty)
                                ? null
                                : _captureAndAnalyze,
                        icon: liveProvider.isScanning && !_uploading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.camera_alt_rounded, size: 18),
                        label: Text(
                          liveProvider.isScanning && !_uploading
                              ? l10n.scanningNow
                              : l10n.captureAnalyzeNow,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: p.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: (_uploading || baseUrl.isEmpty)
                            ? null
                            : _pickAndAnalyzePhoto,
                        icon: _uploading
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: p.primary),
                              )
                            : Icon(Icons.photo_library_outlined,
                                size: 18, color: p.primary),
                        label: Text(
                          _uploading
                              ? l10n.uploadingAnalyzing
                              : l10n.testPhotoGallery,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p.primary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          side: BorderSide(color: p.primary, width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_lastScanResult != null) ...[
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizeDetectionClass(
                              l10n, _lastScanResult!.detectionClass),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: p.textPrimary,
                          ),
                        ),
                        if (_lastScanResult!
                            .guidanceForLocale(settings.locale.languageCode)
                            .isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            _lastScanResult!
                                .guidanceForLocale(settings.locale.languageCode),
                            style: TextStyle(
                                fontSize: 12, color: p.textSecondary),
                          ),
                        ],
                        const SizedBox(height: 10),
                        VoiceoverBar(
                          text: _lastScanResult!
                                  .speechTextForLocale(
                                      settings.locale.languageCode)
                                  .isNotEmpty
                              ? _lastScanResult!.speechTextForLocale(
                                  settings.locale.languageCode)
                              : localizeDetectionClass(
                                  l10n, _lastScanResult!.detectionClass),
                          cycleId: _lastScanResult!.cycleId,
                          diagnosisCode: _lastScanResult!.diagnosisCode,
                          alert: _lastScanResult!.alert,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // ── Camera Info Card ────────────────────────────────
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                child: Container(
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
                        l10n.cameraInfo,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _InfoRow(
                        label: l10n.sourceLabel,
                        value: streaming ? '/api/stream' : '/api/snapshot',
                        ltr: true,
                      ),
                      _InfoRow(
                        label: l10n.cameraLabel,
                        value: backend == 'mock'
                            ? l10n.simulatedFrames
                            : backend.isEmpty
                                ? '-'
                                : backend,
                      ),
                      _InfoRow(
                        label: l10n.lastFrameLabel,
                        value: _lastFrameTime != null
                            ? l10n.secondsAgo(
                                DateTime.now()
                                    .difference(_lastFrameTime!)
                                    .inSeconds,
                              )
                            : '-',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _snapshotImage(String baseUrl) {
    return Image.network(
      '$baseUrl/api/snapshot?t=$_snapshotKey',
      key: ValueKey(_snapshotKey),
      fit: BoxFit.cover,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, _) {
        if (frame != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _lastFrameTime = DateTime.now());
          });
        }
        return child;
      },
      errorBuilder: (context, error, stack) => const _NoSignal(),
    );
  }
}

class _HudPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HudPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(155),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white70),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Paused extends StatelessWidget {
  const _Paused();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141B18),
      child: const Center(
        child: Icon(Icons.pause_circle_outline, size: 48, color: Colors.white38),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  final Color color;
  const _Loading({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141B18),
      child: Center(
        child: CircularProgressIndicator(color: color, strokeWidth: 2),
      ),
    );
  }
}

class _NoConnection extends StatelessWidget {
  const _NoConnection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: const Color(0xFF141B18),
      padding: const EdgeInsets.all(12),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.link_off, size: 40, color: Colors.white38),
              const SizedBox(height: 8),
              Text(
                l10n.notConnected,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.connectNodeFirst,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.white38),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoSignal extends StatelessWidget {
  const _NoSignal();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: const Color(0xFF141B18),
      padding: const EdgeInsets.all(12),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off_outlined,
                  size: 40, color: Colors.white38),
              const SizedBox(height: 8),
              Text(
                l10n.noCameraSignal,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.checkNodeRetrying,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.white38),
              ),
            ],
          ),
        ),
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
          Expanded(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ltr
                  ? Directionality(
                      textDirection: TextDirection.ltr, child: valWidget)
                  : valWidget,
            ),
          ),
        ],
      ),
    );
  }
}
