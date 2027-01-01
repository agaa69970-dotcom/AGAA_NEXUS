import 'package:flutter/material.dart';
import '../core/localization/app_localizations.dart';
import '../core/theme/nexus_theme.dart';
import '../models/portal_item.dart';
import 'portal_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final Locale currentLocale;
  final VoidCallback onToggleLanguage;

  const HomeScreen({
    super.key,
    required this.currentLocale,
    required this.onToggleLanguage,
  });

  static const List<PortalItem> _portals = [
    PortalItem(
      id: 'learning',
      titleKey: 'learning',
      descKey: 'learning_desc',
      icon: Icons.auto_stories_rounded,
      accentColor: NexusTheme.electricBlue,
      gradient: [Color(0xFF00D4FF), Color(0xFF0055FF)],
    ),
    PortalItem(
      id: 'creativity',
      titleKey: 'creativity',
      descKey: 'creativity_desc',
      icon: Icons.palette_rounded,
      accentColor: NexusTheme.neonPurple,
      gradient: [Color(0xFFC77DFF), Color(0xFF7B2CBF)],
    ),
    PortalItem(
      id: 'projects',
      titleKey: 'projects',
      descKey: 'projects_desc',
      icon: Icons.rocket_launch_rounded,
      accentColor: Color(0xFF38BDF8),
      gradient: [Color(0xFF38BDF8), Color(0xFF6366F1)],
    ),
    PortalItem(
      id: 'intelligence',
      titleKey: 'intelligence',
      descKey: 'intelligence_desc',
      icon: Icons.psychology_rounded,
      accentColor: Color(0xFFE879F9),
      gradient: [Color(0xFFE879F9), Color(0xFF00D4FF)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(currentLocale);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.75),
            radius: 1.3,
            colors: [
              Color(0xFF1E1042),
              Color(0xFF06152B),
              NexusTheme.background,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              final crossAxisCount = isWide ? 4 : 2;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: NexusTheme.electricBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: NexusTheme.electricBlue.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            loc.t('status_ready'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: NexusTheme.electricBlue,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: onToggleLanguage,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: NexusTheme.textPrimary,
                            side: BorderSide(
                              color: NexusTheme.neonPurple.withValues(alpha: 0.6),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: const Icon(Icons.language_rounded, size: 18),
                          label: Text(loc.t('lang_switch')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              NexusTheme.electricBlue,
                              NexusTheme.neonPurple,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: NexusTheme.electricBlue.withValues(alpha: 0.45),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.all_inclusive_rounded,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      loc.t('app_title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                        color: NexusTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      loc.t('subtitle'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: NexusTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Expanded(
                      child: GridView.builder(
                        itemCount: _portals.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: isWide ? 0.95 : 0.88,
                        ),
                        itemBuilder: (context, index) {
                          final portal = _portals[index];
                          return _PortalCard(
                            portal: portal,
                            loc: loc,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PortalDetailScreen(
                                    portal: portal,
                                    loc: loc,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PortalCard extends StatelessWidget {
  final PortalItem portal;
  final AppLocalizations loc;
  final VoidCallback onTap;

  const _PortalCard({
    required this.portal,
    required this.loc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: portal.accentColor.withValues(alpha: 0.25),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: NexusTheme.surface.withValues(alpha: 0.85),
            border: Border.all(
              color: portal.accentColor.withValues(alpha: 0.45),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: portal.accentColor.withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: portal.gradient),
                ),
                child: Icon(portal.icon, color: Colors.white, size: 28),
              ),
              const SizedBox(height: 16),
              Text(
                loc.t(portal.titleKey),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: NexusTheme.textPrimary,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                loc.t(portal.descKey),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: NexusTheme.textSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
