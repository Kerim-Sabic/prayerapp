import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../core/app_types.dart';
import '../core/shell_navigation_scope.dart';
import '../widgets/location_status_chip.dart';
import '../widgets/prayer_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final plan = controller.todayPlan;
    final snapshot = controller.prayerSnapshot;
    final navigation = ShellNavigationScope.maybeOf(context);

    if (plan == null || snapshot == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: PrayerLayout.pagePadding(context),
        children: <Widget>[
          PrayerPageBody(
            children: <Widget>[
              const PrayerPageHeader(
                eyebrow: 'Today',
                title: 'The daily brief is still preparing',
                subtitle: 'Prayer schedule, Quran progress, and location context are being assembled.',
              ),
              const SizedBox(height: 18),
              PrayerPanel(
                child: Text(
                  controller.statusMessage ?? 'Unable to build today yet.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ],
      );
    }

    final now = controller.currentLocalDateTime;
    final countdown = _formatCountdown(snapshot.remaining);
    final fastingSummary = controller.ramadanDay == null
        ? 'No Ramadan context today. Sunnah fast suggestions are available in Companion.'
        : 'Ramadan day ${controller.ramadanDay} is active today.';
    final notificationBadgeLabel = !controller.platformReadiness.notificationSchedulingSupported
        ? 'Reminders unsupported'
        : !controller.settings.notificationsEnabled
            ? 'Reminders off'
            : controller.notificationPermissions.fullyGranted
                ? 'Reminders ready'
                : 'Reminders need permission';

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: PrayerLayout.pagePadding(context),
        children: <Widget>[
          PrayerPageBody(
            children: <Widget>[
              Reveal(
                child: PrayerPageHeader(
                  eyebrow: 'Today',
                  title: 'The day is organized around the next right action',
                  subtitle:
                      'Prayer timing, Quran momentum, live Qibla, reminders, and fasting context stay visible in one operational surface.',
                  trailing: LocationStatusChip(location: controller.resolvedLocation),
                ),
              ),
              const SizedBox(height: 22),
              Reveal(
                delay: const Duration(milliseconds: 90),
                child: PrayerPanel(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.9),
                      Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
                      Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.74),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 920;
                      final details = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: <Widget>[
                              PrayerBadge(
                                label: DateFormat('EEEE, d MMMM').format(now),
                                icon: Icons.today_rounded,
                              ),
                              PrayerBadge(
                                label: plan.hijriLabel,
                                icon: Icons.auto_awesome_rounded,
                              ),
                              PrayerBadge(
                                label: notificationBadgeLabel,
                                icon: Icons.notifications_active_rounded,
                                tint: Theme.of(context).colorScheme.surface,
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text('Next prayer', style: Theme.of(context).textTheme.labelMedium),
                          const SizedBox(height: 8),
                          Text(snapshot.next.label, style: Theme.of(context).textTheme.displayMedium),
                          const SizedBox(height: 8),
                          Text(
                            '${DateFormat.jm().format(snapshot.next.time)} • in $countdown',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Current prayer window: ${snapshot.current.label}',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Quran goal: ${controller.quranChallenge.pagesCompletedToday}/${controller.quranChallenge.dailyGoal} pages today.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            fastingSummary,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: <Widget>[
                              FilledButton.icon(
                                onPressed: navigation == null ? null : () => navigation.goTo(1),
                                icon: const Icon(Icons.explore_rounded),
                                label: const Text('Open Qibla'),
                              ),
                              OutlinedButton.icon(
                                onPressed: navigation == null
                                    ? null
                                    : () {
                                        navigation.goTo(2);
                                        controller.openContinueReading();
                                      },
                                icon: const Icon(Icons.menu_book_rounded),
                                label: const Text('Continue Quran'),
                              ),
                              OutlinedButton.icon(
                                onPressed: navigation == null
                                    ? null
                                    : () {
                                        navigation.goTo(3);
                                        controller.setCompanionSection(CompanionSection.tasbih);
                                      },
                                icon: const Icon(Icons.touch_app_rounded),
                                label: const Text('Open Tasbih'),
                              ),
                              OutlinedButton.icon(
                                onPressed: controller.settings.notificationsEnabled
                                    ? null
                                    : () => controller.setNotificationsEnabled(true),
                                icon: const Icon(Icons.notifications_rounded),
                                label: const Text('Enable reminders'),
                              ),
                            ],
                          ),
                        ],
                      );

                      final progress = _HomeProgressCluster(controller: controller);
                      if (compact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            details,
                            const SizedBox(height: 20),
                            progress,
                          ],
                        );
                      }

                      return Row(
                        children: <Widget>[
                          Expanded(flex: 6, child: details),
                          const SizedBox(width: 18),
                          Expanded(flex: 5, child: progress),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Reveal(
                delay: const Duration(milliseconds: 160),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final primary = Column(
                      children: <Widget>[
                        _PrayerBoard(plan: plan, snapshot: snapshot),
                        const SizedBox(height: 14),
                        _SummaryCard(
                          title: 'Location and reminders',
                          subtitle:
                              '${controller.resolvedLocation?.detail ?? 'Location pending'}'
                              '${controller.resolvedLocation?.fallbackReason == null ? '' : '\nFallback: ${controller.resolvedLocation!.fallbackReason}'}'
                              '\n${controller.platformReadiness.notificationDetail}',
                        ),
                      ],
                    );
                    final secondary = Column(
                      children: <Widget>[
                        _SummaryCard(
                          title: 'Quran journey',
                          subtitle:
                              'Streak ${controller.quranChallenge.streakCount}, best ${controller.quranChallenge.bestStreak}, last page ${controller.quranChallenge.lastReadPage}.',
                        ),
                        const SizedBox(height: 14),
                        _SummaryCard(
                          title: 'Fasting context',
                          subtitle: fastingSummary,
                        ),
                      ],
                    );

                    if (constraints.maxWidth < 1120) {
                      return Column(
                        children: <Widget>[
                          primary,
                          const SizedBox(height: 14),
                          secondary,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(flex: 8, child: primary),
                        const SizedBox(width: 14),
                        Expanded(flex: 5, child: secondary),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatCountdown(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '$hours h ${minutes.toString().padLeft(2, '0')} min';
    }
    return '${duration.inMinutes} min';
  }
}

class _HomeProgressCluster extends StatelessWidget {
  const _HomeProgressCluster({
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return PrayerPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Daily pulse',
            subtitle: 'Prayer, Quran, and fasting in one glance.',
          ),
          const SizedBox(height: 16),
          _PulseMetric(
            label: 'Quran',
            value: '${controller.quranChallenge.pagesCompletedToday}/${controller.quranChallenge.dailyGoal}',
            caption: 'pages today',
          ),
          const SizedBox(height: 14),
          _PulseMetric(
            label: 'Streak',
            value: '${controller.quranChallenge.streakCount}',
            caption: 'days',
          ),
          const SizedBox(height: 14),
          _PulseMetric(
            label: 'Hijri',
            value: controller.ramadanDay == null ? 'Normal day' : 'Ramadan ${controller.ramadanDay}',
            caption: controller.hijriDateLabel,
          ),
        ],
      ),
    );
  }
}

class _PulseMetric extends StatelessWidget {
  const _PulseMetric({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 78,
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.titleLarge),
        ),
        Flexible(
          child: Text(
            caption,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _PrayerBoard extends StatelessWidget {
  const _PrayerBoard({
    required this.plan,
    required this.snapshot,
  });

  final PrayerDayPlan plan;
  final PrayerSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return PrayerPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Today’s prayer board',
            subtitle: 'The current and upcoming prayer windows stay clearly marked.',
          ),
          const SizedBox(height: 16),
          ...List<Widget>.generate(plan.prayers.length, (index) {
            final prayer = plan.prayers[index];
            final isCurrent = prayer.label == snapshot.current.label;
            final isNext = prayer.label == snapshot.next.label;
            return Padding(
              padding: EdgeInsets.only(bottom: index == plan.prayers.length - 1 ? 0 : 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: (isCurrent || isNext)
                      ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.55)
                      : Theme.of(context).colorScheme.surface.withValues(alpha: 0.6),
                  border: Border.all(
                    color: isCurrent || isNext
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.25)
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(prayer.label, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(prayer.caption, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    if (isCurrent)
                      const PrayerBadge(label: 'Current')
                    else if (isNext)
                      const PrayerBadge(label: 'Next'),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat.jm().format(prayer.time),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return PrayerPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
