import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../l10n/app_localizations.dart';
import '../providers/connection_provider.dart';
import '../providers/settings_provider.dart';
import '../services/node_discovery.dart';
import '../theme.dart';
import '../utils/validators.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key, this.discovery});

  /// Injected in tests.
  final NodeDiscovery? discovery;

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _ipController = TextEditingController();
  final _portController =
      TextEditingController(text: FarmLensConstants.defaultDevicePort);
  final _apiKeyController = TextEditingController();
  List<String> _recentUrls = [];
  bool _isConnecting = false;
  bool _manualExpanded = true;

  bool _isScanning = false;
  bool _scanDone = false;
  double _scanProgress = 0;
  final List<DiscoveredNode> _found = [];

  late final AnimationController _radarCtrl;

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(FarmLensConstants.prefKeyBaseUrl) ?? '';
    final recents =
        prefs.getStringList(FarmLensConstants.prefKeyRecentUrls) ?? [];

    final savedKey = prefs.getString(FarmLensConstants.prefKeyApiKey) ?? '';
    if (mounted) _apiKeyController.text = savedKey;
    if (saved.isNotEmpty) {
      final uri = Uri.tryParse(saved);
      if (uri != null && mounted) {
        _ipController.text = uri.host;
        _portController.text = uri.port.toString();
      }
    }
    if (mounted) {
      setState(() => _recentUrls = recents.take(3).toList());
    }
  }

  Future<void> _saveRecent(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final recents =
        prefs.getStringList(FarmLensConstants.prefKeyRecentUrls) ?? [];
    recents.remove(url);
    recents.insert(0, url);
    await prefs.setStringList(
        FarmLensConstants.prefKeyRecentUrls, recents.take(3).toList());
  }

  void _fillFromRecent(String url) {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      setState(() => _manualExpanded = true);
      _ipController.text = uri.host;
      _portController.text = uri.port.toString();
    }
  }

  @override
  void dispose() {
    _radarCtrl.dispose();
    _ipController.dispose();
    _portController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  String? _validateIp(String? value) {
    final raw = validateHost(value);
    if (raw == null) return null;
    final l10n = AppLocalizations.of(context)!;
    return l10n.errInvalidIpv4;
  }

  String? _validatePort(String? value) {
    final raw = validatePort(value);
    if (raw == null) return null;
    return AppLocalizations.of(context)!.errInvalidPort;
  }

  Future<void> _findNodes() async {
    setState(() {
      _isScanning = true;
      _scanDone = false;
      _scanProgress = 0;
      _found.clear();
    });
    _radarCtrl.repeat();

    final saved = Uri.tryParse(
            Provider.of<SettingsProvider>(context, listen: false).deviceBaseUrl)
        ?.host;
    final discovery = widget.discovery ?? NodeDiscovery();
    final nodes = await discovery.scan(
      preferredHosts: [saved ?? '', FarmLensConstants.defaultHostname],
      onFound: (node) {
        if (!mounted) return;
        setState(() {
          _found.removeWhere((n) => n.nodeId == node.nodeId);
          _found.add(node);
        });
      },
      onProgress: (checked, total) {
        if (!mounted || total == 0) return;
        setState(() => _scanProgress = checked / total);
      },
    );
    if (!mounted) return;
    _radarCtrl.stop();
    setState(() {
      _isScanning = false;
      _scanDone = true;
    });
    if (nodes.length == 1) {
      await _connectTo(nodes.first.baseUrl);
    } else if (nodes.isEmpty) {
      _showError(AppLocalizations.of(context)!.errNoNodeFound);
    }
  }

  void _showError(String message) {
    final p = context.palette;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: p.alert,
      ),
    );
  }

  Future<void> _handleConnect() async {
    if (!_manualExpanded) {
      setState(() => _manualExpanded = true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final ip = _ipController.text.trim();
    final port = _portController.text.trim();
    await _connectTo('http://$ip:$port');
  }

  Future<void> _connectTo(String baseUrl) async {
    final ip = Uri.tryParse(baseUrl)?.host ?? baseUrl;
    setState(() => _isConnecting = true);

    final connProvider =
        Provider.of<ConnectionProvider>(context, listen: false);
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);

    final success = await connProvider.connect(baseUrl);

    if (!mounted) return;
    setState(() => _isConnecting = false);

    if (success) {
      await settingsProvider.saveDeviceUrl(
        baseUrl,
        apiKey: _apiKeyController.text.trim(),
      );
      await _saveRecent(baseUrl);
      if (!mounted) return;
      context.go('/main');
    } else {
      final l10n = AppLocalizations.of(context)!;
      final err = connProvider.errorMessage ?? l10n.errGenericConnect;
      String message = err;
      if (err.toLowerCase().contains('socket') ||
          err.toLowerCase().contains('network')) {
        message = l10n.errSameNetwork;
      } else if (err.toLowerCase().contains('timeout')) {
        message = l10n.errTimeout(FarmLensConstants.apiTimeoutSeconds);
      } else if (ip.contains('.local')) {
        message = l10n.errLocalReach(ip);
      }
      _showError(message);
    }
  }

  InputDecoration _fieldDecoration(String hint) {
    final p = context.palette;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: p.textSecondary, fontSize: 13),
      filled: true,
      fillColor: p.surface,
      contentPadding:
          const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.alert),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.alert, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: p.surface,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header with AR | EN & Theme switcher ─────────
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 0),
              child: Row(
                children: [
                  _LangSwitchPill(settings: settings),
                  const Spacer(),
                  IconButton(
                    onPressed: settings.toggleThemeMode,
                    tooltip: settings.isDarkMode
                        ? l10n.themeLight
                        : l10n.themeDark,
                    icon: Icon(
                      settings.isDarkMode
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: p.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [p.heroHealthyStart, p.heroHealthyEnd],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.eco_rounded,
                            size: 34,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.appTitle,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: p.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.appTagline,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Radar Find My Node Card ──────────────────
                        _FindNodeCard(
                          scanning: _isScanning,
                          progress: _scanProgress,
                          enabled: !_isScanning && !_isConnecting,
                          radarAnimation: _radarCtrl,
                          onTap: _findNodes,
                        ),
                        if (_found.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          ..._found.map((n) => _FoundNodeTile(
                                node: n,
                                onTap: _isConnecting
                                    ? null
                                    : () => _connectTo(n.baseUrl),
                              )),
                        ] else if (_scanDone) ...[
                          const SizedBox(height: 10),
                          Text(
                            l10n.scanEmptyHelp,
                            key: const Key('scan-empty'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: p.textSecondary,
                            ),
                          ),
                        ],

                        const SizedBox(height: 14),

                        // ── Divider ──────────────────────────────────
                        Row(
                          children: [
                            const Expanded(child: SizedBox()),
                            Expanded(
                              flex: 2,
                              child: Divider(color: p.border),
                            ),
                            Flexible(
                              flex: 4,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.symmetric(
                                    horizontal: 10),
                                child: Text(
                                  l10n.orEnterManually,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Divider(color: p.border),
                            ),
                            const Expanded(child: SizedBox()),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // ── Collapsible Manual Form Card ─────────────
                        Container(
                          decoration: BoxDecoration(
                            color: p.card,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: p.border, width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => setState(
                                    () => _manualExpanded = !_manualExpanded),
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      18, 14, 14, 14),
                                  child: Row(
                                    children: [
                                      Icon(Icons.tune_rounded,
                                          size: 18, color: p.primary),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          l10n.manualConnection,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        _manualExpanded
                                            ? Icons.expand_less_rounded
                                            : Icons.expand_more_rounded,
                                        color: p.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (_manualExpanded)
                                Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      18, 0, 18, 18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Divider(color: p.border, height: 1),
                                      const SizedBox(height: 14),
                                      Text(
                                        l10n.deviceHostLabel,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: p.textSecondary),
                                      ),
                                      const SizedBox(height: 6),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: TextFormField(
                                          controller: _ipController,
                                          keyboardType: TextInputType.url,
                                          autocorrect: false,
                                          validator: _validateIp,
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: p.textPrimary),
                                          decoration: _fieldDecoration(
                                            l10n.deviceHostHint(
                                                FarmLensConstants
                                                    .defaultHostname),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        l10n.portLabel,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: p.textSecondary),
                                      ),
                                      const SizedBox(height: 6),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: TextFormField(
                                          controller: _portController,
                                          keyboardType: TextInputType.number,
                                          validator: _validatePort,
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: p.textPrimary),
                                          decoration: _fieldDecoration(
                                              FarmLensConstants
                                                  .defaultDevicePort),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        l10n.portHelper,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: p.textSecondary),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        l10n.apiKeyLabel,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: p.textSecondary),
                                      ),
                                      const SizedBox(height: 6),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: TextFormField(
                                          key: const Key('api-key-field'),
                                          controller: _apiKeyController,
                                          obscureText: true,
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: p.textPrimary),
                                          decoration: _fieldDecoration(
                                              l10n.apiKeyHint),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ── Connect Button ───────────────────────────
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isConnecting ? null : _handleConnect,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              backgroundColor: p.primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: p.primary.withAlpha(153),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            child: _isConnecting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    l10n.connectArrow,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),

                        // ── Recent IPs ───────────────────────────────
                        if (_recentUrls.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Text(
                                l10n.recentLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: _recentUrls.map((url) {
                                    final uri = Uri.tryParse(url);
                                    final label = uri != null
                                        ? '${uri.host}:${uri.port}'
                                        : url;
                                    return ActionChip(
                                      label: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: p.primary,
                                          ),
                                        ),
                                      ),
                                      onPressed: () => _fillFromRecent(url),
                                      backgroundColor: Colors.transparent,
                                      side: BorderSide(
                                          color: p.primary, width: 1),
                                      padding: EdgeInsets.zero,
                                      visualDensity: VisualDensity.compact,
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangSwitchPill extends StatelessWidget {
  final SettingsProvider settings;
  const _LangSwitchPill({required this.settings});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isAr = settings.isArabic;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SegOption(
            label: 'AR',
            selected: isAr,
            onTap: () => settings.setLocale(const Locale('ar')),
          ),
          _SegOption(
            label: 'EN',
            selected: !isAr,
            onTap: () => settings.setLocale(const Locale('en')),
          ),
        ],
      ),
    );
  }
}

class _SegOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SegOption({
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
            const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? p.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : p.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FindNodeCard extends StatelessWidget {
  final bool scanning;
  final double progress;
  final bool enabled;
  final Animation<double> radarAnimation;
  final VoidCallback onTap;

  const _FindNodeCard({
    required this.scanning,
    required this.progress,
    required this.enabled,
    required this.radarAnimation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return Material(
      color: p.chipBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: const Key('find-node'),
        borderRadius: BorderRadius.circular(18),
        onTap: enabled ? onTap : null,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.primary.withAlpha(90), width: 1.2),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (scanning)
                          AnimatedBuilder(
                            animation: radarAnimation,
                            builder: (context, _) => Container(
                              width: 24 + 16 * radarAnimation.value,
                              height: 24 + 16 * radarAnimation.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.primary.withAlpha(
                                  ((1 - radarAnimation.value) * 90).round(),
                                ),
                              ),
                            ),
                          ),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: p.primary.withAlpha(32),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.radar_rounded,
                              size: 20, color: p.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scanning
                              ? l10n.findNodeScanning
                              : l10n.findNodeTitle,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.findNodeSubtitle,
                          style: TextStyle(
                            fontSize: 11,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (scanning)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: p.primary),
                    )
                  else
                    Icon(Icons.arrow_forward_ios_rounded,
                        size: 14, color: p.primary),
                ],
              ),
              if (scanning) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress > 0 ? progress : null,
                    minHeight: 4,
                    color: p.primary,
                    backgroundColor: p.primary.withAlpha(40),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FoundNodeTile extends StatelessWidget {
  final DiscoveredNode node;
  final VoidCallback? onTap;

  const _FoundNodeTile({required this.node, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final title = node.nodeName.isNotEmpty && node.nodeName != node.nodeId
        ? '${node.nodeId} · ${node.nodeName}'
        : node.nodeId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: Key('found-${node.host}'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border, width: 1),
            ),
            child: Row(
              children: [
                Icon(Icons.memory_rounded, size: 22, color: p.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${node.host}:${node.port}',
                              style: TextStyle(
                                fontSize: 11,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                          if (node.cameraBackend.isNotEmpty)
                            _NodeMiniBadge(
                              icon: Icons.videocam_outlined,
                              label: node.cameraBackend,
                            ),
                          _NodeMiniBadge(
                            icon: Icons.psychology_outlined,
                            label: node.simulated
                                ? l10n.aiModeMock
                                : l10n.aiModeAuto,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.connectButton,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NodeMiniBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _NodeMiniBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: p.chipBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: p.primary),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: p.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
