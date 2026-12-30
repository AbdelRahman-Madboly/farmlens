import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../l10n/app_localizations.dart';
import '../providers/connection_provider.dart';
import '../providers/settings_provider.dart';
import '../services/node_discovery.dart';
import '../theme.dart';

/// Finds the node on start: the saved address, farmlens.local, then a scan of
/// the phone's Wi-Fi or hotspot network.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.discovery});

  /// Injected in tests.
  final NodeDiscovery? discovery;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

enum _SplashStage { idle, connecting, searching }

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  _SplashStage _stage = _SplashStage.idle;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _navigate();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final settings = Provider.of<SettingsProvider>(context, listen: false);
    int waited = 0;
    while (!settings.isLoaded && waited < 30) {
      await Future.delayed(const Duration(milliseconds: 100));
      waited++;
      if (!mounted) return;
    }

    if (!mounted) return;
    final connection = Provider.of<ConnectionProvider>(context, listen: false);
    final savedHost = Uri.tryParse(settings.deviceBaseUrl)?.host ?? '';
    setState(() => _stage =
        savedHost.isEmpty ? _SplashStage.searching : _SplashStage.connecting);

    final discovery = widget.discovery ?? NodeDiscovery();
    final nodes = await discovery.scan(
      preferredHosts: [savedHost, FarmLensConstants.defaultHostname],
      stopAtFirst: true,
      onProgress: (_, __) {
        if (mounted && _stage != _SplashStage.searching) {
          setState(() => _stage = _SplashStage.searching);
        }
      },
    );
    if (!mounted) return;

    final ok =
        nodes.isNotEmpty && await connection.connect(nodes.first.baseUrl);
    if (ok) await settings.saveDeviceUrl(nodes.first.baseUrl);
    if (!mounted) return;
    context.go(ok ? '/main' : '/connect');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;

    final message = switch (_stage) {
      _SplashStage.idle => '',
      _SplashStage.connecting => l10n.splashConnecting,
      _SplashStage.searching => l10n.splashSearching,
    };

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [p.heroHealthyStart, p.heroHealthyEnd],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (context, child) {
                      final scale = 0.94 + (_pulseCtrl.value * 0.12);
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(36),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withAlpha(90),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        size: 52,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.appTitle,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.appTagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withAlpha(220),
                    ),
                  ),
                  const SizedBox(height: 44),
                  const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    key: const Key('splash-message'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withAlpha(230),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
