import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'core/app_controller.dart';
import 'core/app_identity.dart';
import 'core/app_types.dart';
import 'core/shell_navigation_scope.dart';
import 'screens/companion_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/qibla_screen.dart';
import 'screens/quran_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/prayer_theme.dart';
import 'widgets/prayer_ui.dart';
import 'widgets/quran_mini_player.dart';

class PrayerApp extends StatelessWidget {
  const PrayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        return MaterialApp(
          title: appBrandName,
          debugShowCheckedModeBanner: false,
          theme: PrayerTheme.light(),
          darkTheme: PrayerTheme.dark(),
          themeMode: controller.settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                disableAnimations: controller.settings.motionReduced,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const <Locale>[
            Locale('en'),
            Locale('ar'),
          ],
          home: const _AppShell(),
        );
      },
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _selectedIndex = 0;

  static const _destinations = <({String label, IconData icon})>[
    (label: 'Today', icon: Icons.schedule_rounded),
    (label: 'Qibla', icon: Icons.explore_rounded),
    (label: 'Quran', icon: Icons.menu_book_rounded),
    (label: 'Companion', icon: Icons.dashboard_customize_rounded),
    (label: 'Settings', icon: Icons.tune_rounded),
  ];

  void _setSelectedIndex(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final pages = <Widget>[
      const DashboardScreen(),
      const QiblaScreen(),
      const QuranScreen(),
      const CompanionScreen(),
      const SettingsScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final windowClass = PrayerLayout.classForWidth(constraints.maxWidth);
        final compact = windowClass == PrayerWindowClass.compact;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: <Widget>[
              const Positioned.fill(child: _Backdrop()),
              Positioned.fill(
                child: ShellNavigationScope(
                  selectedIndex: _selectedIndex,
                  onSelected: _setSelectedIndex,
                  child: SafeArea(
                    bottom: false,
                    child: controller.isBootstrapping
                        ? _SplashView(controller: controller)
                        : compact
                            ? _CompactShell(
                                selectedIndex: _selectedIndex,
                                destinations: _destinations,
                                onSelected: _setSelectedIndex,
                                page: _ShellPageHost(
                                  pageKey: ValueKey<int>(_selectedIndex),
                                  child: pages[_selectedIndex],
                                ),
                              )
                            : _AdaptiveShell(
                                selectedIndex: _selectedIndex,
                                controller: controller,
                                destinations: _destinations,
                                onSelected: _setSelectedIndex,
                                windowClass: windowClass,
                                child: _ShellPageHost(
                                  pageKey: ValueKey<int>(_selectedIndex),
                                  child: pages[_selectedIndex],
                                ),
                              ),
                  ),
                ),
              ),
              if (!controller.isBootstrapping && controller.playbackState.hasActiveItem)
                _StickyPlayerDock(
                  compact: compact,
                  controller: controller,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CompactShell extends StatelessWidget {
  const _CompactShell({
    required this.selectedIndex,
    required this.destinations,
    required this.onSelected,
    required this.page,
  });

  final int selectedIndex;
  final List<({String label, IconData icon})> destinations;
  final ValueChanged<int> onSelected;
  final Widget page;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned.fill(child: page),
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: SafeArea(
            top: false,
            child: _FloatingNavBar(
              selectedIndex: selectedIndex,
              onSelected: onSelected,
              destinations: destinations,
            ),
          ),
        ),
      ],
    );
  }
}

class _AdaptiveShell extends StatelessWidget {
  const _AdaptiveShell({
    required this.selectedIndex,
    required this.controller,
    required this.destinations,
    required this.onSelected,
    required this.windowClass,
    required this.child,
  });

  final int selectedIndex;
  final AppController controller;
  final List<({String label, IconData icon})> destinations;
  final ValueChanged<int> onSelected;
  final PrayerWindowClass windowClass;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final condensed = windowClass == PrayerWindowClass.medium;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: condensed ? 102 : 300,
            child: _NavigationDock(
              selectedIndex: selectedIndex,
              onSelected: onSelected,
              destinations: destinations,
              condensed: condensed,
              controller: controller,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ShellRibbon(
                  controller: controller,
                  condensed: condensed,
                  destinationLabel: destinations[selectedIndex].label,
                ),
                const SizedBox(height: 18),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShellPageHost extends StatelessWidget {
  const _ShellPageHost({
    required this.pageKey,
    required this.child,
  });

  final Key pageKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duration = disableAnimations ? Duration.zero : const Duration(milliseconds: 450);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0.02, 0),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: KeyedSubtree(
        key: pageKey,
        child: child,
      ),
    );
  }
}

class _NavigationDock extends StatelessWidget {
  const _NavigationDock({
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
    required this.condensed,
    required this.controller,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<({String label, IconData icon})> destinations;
  final bool condensed;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final snapshot = controller.prayerSnapshot;
    final nextPrayer = snapshot?.next.label ?? 'Prayer sync';
    final location = controller.resolvedLocation?.label ?? 'Location pending';

    return PrayerPanel(
      padding: EdgeInsets.all(condensed ? 14 : 18),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          scheme.surface.withValues(alpha: 0.9),
          scheme.surface.withValues(alpha: 0.74),
          scheme.secondaryContainer.withValues(alpha: 0.58),
        ],
      ),
      child: Column(
        crossAxisAlignment: condensed ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: <Widget>[
          _BrandPlaque(condensed: condensed),
          const SizedBox(height: 18),
          for (var i = 0; i < destinations.length; i++) ...<Widget>[
            _DockDestination(
              label: destinations[i].label,
              icon: destinations[i].icon,
              selected: selectedIndex == i,
              condensed: condensed,
              onTap: () => onSelected(i),
            ),
            if (i != destinations.length - 1) const SizedBox(height: 8),
          ],
          const Spacer(),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(condensed ? 12 : 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: scheme.primaryContainer.withValues(alpha: 0.48),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment:
                  condensed ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.brightness_5_rounded, color: scheme.primary),
                const SizedBox(height: 10),
                Text(
                  nextPrayer,
                  textAlign: condensed ? TextAlign.center : TextAlign.start,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (!condensed) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(location, style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandPlaque extends StatelessWidget {
  const _BrandPlaque({
    required this.condensed,
  });

  final bool condensed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: condensed ? 12 : 18,
        vertical: condensed ? 14 : 18,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            scheme.primaryContainer.withValues(alpha: 0.92),
            scheme.secondaryContainer.withValues(alpha: 0.88),
            scheme.surface.withValues(alpha: 0.8),
          ],
        ),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: condensed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _BrandMark(size: 44),
                const SizedBox(height: 12),
                Text(
                  appBrandName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            )
          : Row(
              children: <Widget>[
                _BrandMark(size: 54),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(appBrandName, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(appBrandTagline, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            scheme.primary,
            scheme.tertiary,
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Icon(Icons.nights_stay_rounded, color: scheme.onPrimary, size: size * 0.46),
    );
  }
}

class _DockDestination extends StatelessWidget {
  const _DockDestination({
    required this.label,
    required this.icon,
    required this.selected,
    required this.condensed,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool condensed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: condensed ? 10 : 14,
          vertical: condensed ? 12 : 14,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: selected
              ? LinearGradient(
                  colors: <Color>[
                    scheme.primaryContainer.withValues(alpha: 0.95),
                    scheme.secondaryContainer.withValues(alpha: 0.9),
                  ],
                )
              : null,
          border: Border.all(
            color: selected ? scheme.primary.withValues(alpha: 0.28) : Colors.transparent,
          ),
        ),
        child: condensed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    icon,
                    color:
                        selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              )
            : Row(
                children: <Widget>[
                  Icon(
                    icon,
                    color:
                        selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: selected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ShellRibbon extends StatelessWidget {
  const _ShellRibbon({
    required this.controller,
    required this.condensed,
    required this.destinationLabel,
  });

  final AppController controller;
  final bool condensed;
  final String destinationLabel;

  @override
  Widget build(BuildContext context) {
    final now = controller.currentLocalDateTime;
    final snapshot = controller.prayerSnapshot;
    final scheme = Theme.of(context).colorScheme;
    final nextPrayer =
        snapshot == null ? 'Syncing prayer plan' : 'Next ${snapshot.next.label}';
    final location = controller.resolvedLocation?.label ?? 'Location pending';

    return PrayerPanel(
      padding: EdgeInsets.all(condensed ? 16 : 18),
      gradient: LinearGradient(
        colors: <Color>[
          scheme.surface.withValues(alpha: 0.9),
          scheme.primaryContainer.withValues(alpha: 0.44),
          scheme.surface.withValues(alpha: 0.82),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 900;
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(destinationLabel.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              Text(
                DateFormat('EEEE, d MMMM').format(now),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(location, style: Theme.of(context).textTheme.bodySmall),
            ],
          );

          final actions = Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PrayerBadge(
                label: nextPrayer,
                icon: Icons.timelapse_rounded,
                tint: scheme.secondaryContainer,
              ),
              PrayerBadge(
                label: DateFormat.jm().format(now),
                icon: Icons.watch_later_outlined,
                tint: scheme.primaryContainer,
              ),
              IconButton.filledTonal(
                tooltip: 'Refresh prayer data',
                onPressed: controller.refreshAll,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          );

          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                details,
                const SizedBox(height: 14),
                actions,
              ],
            );
          }

          return Row(
            children: <Widget>[
              Expanded(child: details),
              const SizedBox(width: 12),
              actions,
            ],
          );
        },
      ),
    );
  }
}

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<({String label, IconData icon})> destinations;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.75)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.2),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Row(
                children: List<Widget>.generate(destinations.length, (index) {
                  final destination = destinations[index];
                  final selected = index == selectedIndex;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => onSelected(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: selected
                                ? LinearGradient(
                                    colors: <Color>[
                                      scheme.primaryContainer.withValues(alpha: 0.92),
                                      scheme.secondaryContainer.withValues(alpha: 0.92),
                                    ],
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                destination.icon,
                                size: 20,
                                color:
                                    selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                destination.label,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: selected
                                          ? scheme.onPrimaryContainer
                                          : scheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StickyPlayerDock extends StatelessWidget {
  const _StickyPlayerDock({
    required this.compact,
    required this.controller,
  });

  final bool compact;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: compact ? 820 : 520),
        child: QuranMiniPlayer(
          compact: compact,
          playbackState: controller.playbackState,
          reciterLabel: controller.settings.reciter.label,
          onTogglePlayback: controller.togglePlayback,
          onStop: controller.stopAudio,
          onNext: controller.playNext,
          onPrevious: controller.playPrevious,
          onClose: controller.dismissPlayer,
        ),
      ),
    );

    if (compact) {
      return Positioned(
        left: 12,
        right: 12,
        bottom: 102,
        child: content,
      );
    }

    return Positioned(
      right: 18,
      bottom: 18,
      child: content,
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const <Color>[
                  Color(0xFF071014),
                  Color(0xFF0B171C),
                  Color(0xFF111A1F),
                ]
              : const <Color>[
                  Color(0xFFFBF4E7),
                  Color(0xFFF0E6D4),
                  Color(0xFFECE4D8),
                ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _BackdropPainter(
                dark: dark,
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -10,
            child: _GlowBlob(
              size: 240,
              color: dark ? const Color(0xFFE2B55E) : const Color(0xFFD7A54E),
            ),
          ),
          Positioned(
            left: -70,
            top: 220,
            child: _GlowBlob(
              size: 260,
              color: dark ? const Color(0xFF2A645C) : const Color(0xFF91C4B8),
            ),
          ),
          Positioned(
            right: -40,
            bottom: 120,
            child: _GlowBlob(
              size: 220,
              color: dark ? const Color(0xFF844C3D) : const Color(0xFFDEAA98),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color.withValues(alpha: 0.36),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter({
    required this.dark,
  });

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = (dark ? const Color(0x22F4DFC2) : const Color(0x22966A2A));

    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = (dark ? const Color(0x22FFF0D4) : const Color(0x227A6140));

    final centerX = size.width / 2;
    final archHeights = <double>[size.height * 0.22, size.height * 0.34, size.height * 0.5];

    for (final archHeight in archHeights) {
      final rect = Rect.fromCenter(
        center: Offset(centerX, archHeight),
        width: size.width * 1.15,
        height: archHeight * 1.4,
      );
      canvas.drawArc(rect, math.pi, math.pi, false, linePaint);
    }

    for (double x = 24; x < size.width; x += 28) {
      for (double y = 60; y < size.height; y += 36) {
        final shouldSkip = y < 120 && x > size.width * 0.2 && x < size.width * 0.8;
        if (!shouldSkip) {
          canvas.drawCircle(Offset(x, y), 1.1, dotPaint);
        }
      }
    }

    final radial = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          (dark ? Colors.white : const Color(0xFFCA9A4A)).withValues(
            alpha: dark ? 0.08 : 0.06,
          ),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(centerX, 140), radius: size.width * 0.46),
      );
    canvas.drawCircle(Offset(centerX, 140), size.width * 0.46, radial);
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) => oldDelegate.dark != dark;
}

class _SplashView extends StatelessWidget {
  const _SplashView({
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stages = StartupStage.values
        .where((stage) => stage != StartupStage.ready)
        .toList(growable: false);
    final activeStage =
        controller.startupStage == StartupStage.ready ? stages.last : controller.startupStage;
    final activeIndex = stages.indexOf(activeStage).clamp(0, stages.length - 1);
    final progress = (activeIndex + 1) / stages.length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Reveal(
            child: PrayerPanel(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  scheme.surface.withValues(alpha: 0.96),
                  scheme.primaryContainer.withValues(alpha: 0.7),
                  scheme.secondaryContainer.withValues(alpha: 0.58),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 760;
                  final lead = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PrayerBadge(
                        label: 'Preparing local experience',
                        icon: Icons.auto_awesome_rounded,
                        tint: scheme.secondaryContainer,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _BrandMark(size: compact ? 78 : 92),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  appBrandName,
                                  style: Theme.of(context).textTheme.displaySmall,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  appBrandTagline,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Prayer timing, Quran continuity, reminders, and Qibla precision are being prepared without blocking the rest of the app longer than necessary.',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: const <Widget>[
                          PrayerBadge(label: 'Offline-first'),
                          PrayerBadge(label: 'Local reminders'),
                          PrayerBadge(label: 'Live Qibla'),
                        ],
                      ),
                      if (controller.statusMessage != null) ...<Widget>[
                        const SizedBox(height: 18),
                        Text(
                          controller.statusMessage!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  );

                  final trail = Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      color: scheme.surface.withValues(alpha: 0.72),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Bootstrap',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          activeStage.label,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activeStage.subtitle,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            minHeight: 7,
                            value: progress,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ...List<Widget>.generate(stages.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == stages.length - 1 ? 0 : 14,
                            ),
                            child: _BootstrapRow(
                              stage: stages[index],
                              state: index < activeIndex
                                  ? _BootstrapRowState.complete
                                  : index == activeIndex
                                      ? _BootstrapRowState.active
                                      : _BootstrapRowState.pending,
                            ),
                          );
                        }),
                      ],
                    ),
                  );

                  if (compact) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        lead,
                        const SizedBox(height: 22),
                        trail,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 7, child: lead),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: trail),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _BootstrapRowState { complete, active, pending }

class _BootstrapRow extends StatelessWidget {
  const _BootstrapRow({
    required this.stage,
    required this.state,
  });

  final StartupStage stage;
  final _BootstrapRowState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      _BootstrapRowState.complete => scheme.primary,
      _BootstrapRowState.active => scheme.secondary,
      _BootstrapRowState.pending => scheme.outline,
    };
    final icon = switch (state) {
      _BootstrapRowState.complete => Icons.check_circle_rounded,
      _BootstrapRowState.active => Icons.auto_awesome_rounded,
      _BootstrapRowState.pending => Icons.radio_button_unchecked_rounded,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                stage.label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color),
              ),
              const SizedBox(height: 3),
              Text(
                stage.subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color.withValues(alpha: state == _BootstrapRowState.pending ? 0.72 : 1),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
