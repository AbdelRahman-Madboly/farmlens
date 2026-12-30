import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/live_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/voiceover_provider.dart';
import '../theme.dart';
import 'alerts_screen.dart';
import 'camera_screen.dart';
import 'dashboard_screen.dart';
import 'log_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final live = context.watch<LiveProvider>();
    final settings = context.watch<SettingsProvider>();
    final voiceover = Provider.of<VoiceoverProvider>(context, listen: false);

    // Trigger auto-speak safely after frame if a new alert arrived
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      voiceover.handleLiveUpdate(live.latest, settings: settings);
    });

    return Scaffold(
      backgroundColor: p.surface,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const DashboardScreen(),
          // The stream runs only while the Camera tab is showing.
          CameraScreen(active: _currentIndex == 1),
          const AlertsScreen(),
          const LogScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: _FarmLensBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        alertCount: live.unreadAlertCount,
      ),
    );
  }
}

class _FarmLensBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int alertCount;

  const _FarmLensBottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.alertCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 10),
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(p.isDark ? 70 : 18),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavItem(
                icon: Icons.dashboard_outlined,
                activeIcon: Icons.dashboard_rounded,
                label: l10n.navDashboard,
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.videocam_outlined,
                activeIcon: Icons.videocam_rounded,
                label: l10n.navCamera,
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.notifications_outlined,
                activeIcon: Icons.notifications_rounded,
                label: l10n.navAlerts,
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
                badgeCount: alertCount,
              ),
              _NavItem(
                icon: Icons.list_alt_outlined,
                activeIcon: Icons.list_alt_rounded,
                label: l10n.navLog,
                isSelected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
              _NavItem(
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings_rounded,
                label: l10n.navSettings,
                isSelected: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = isSelected ? p.primary : p.textSecondary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? p.chipBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isSelected ? activeIcon : icon,
                    size: 22,
                    color: color,
                  ),
                ),
                if (badgeCount > 0)
                  PositionedDirectional(
                    top: -2,
                    end: 2,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16),
                      height: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: p.alert,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            badgeCount > 9 ? '9+' : '$badgeCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
