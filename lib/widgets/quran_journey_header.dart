import 'package:flutter/material.dart';

import '../core/companion_models.dart';
import 'prayer_ui.dart';

class QuranJourneyHeader extends StatelessWidget {
  const QuranJourneyHeader({
    required this.challenge,
    required this.pagesPerDay,
    required this.onContinue,
    required this.onEditGoal,
    required this.onEditKhatma,
    required this.khatmaStatusLabel,
    super.key,
  });

  final QuranChallengeState challenge;
  final int pagesPerDay;
  final VoidCallback onContinue;
  final VoidCallback onEditGoal;
  final VoidCallback onEditKhatma;
  final String khatmaStatusLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PrayerPanel(
      accent: scheme.primary,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          scheme.primaryContainer.withValues(alpha: 0.9),
          scheme.surface.withValues(alpha: 0.88),
          scheme.secondaryContainer.withValues(alpha: 0.74),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 900;
          final stats = Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              PrayerBadge(
                label: '${challenge.pagesCompletedToday}/${challenge.dailyGoal} pages today',
                icon: Icons.menu_book_rounded,
              ),
              PrayerBadge(
                label: '${challenge.streakCount} day streak',
                icon: Icons.local_fire_department_rounded,
                tint: scheme.secondaryContainer,
              ),
              PrayerBadge(
                label: 'Best ${challenge.bestStreak}',
                icon: Icons.workspace_premium_rounded,
                tint: scheme.tertiaryContainer,
              ),
              PrayerBadge(
                label: challenge.khatmaPlan.isActive
                    ? '$pagesPerDay pages/day'
                    : 'Khatma plan off',
                icon: Icons.flag_rounded,
                tint: scheme.surface,
              ),
            ],
          );

          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Quran journey', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Text(
                'A daily reading flow with calm momentum, explicit playback, and page-based continuity',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              stats,
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: onContinue,
                    icon: const Icon(Icons.play_circle_rounded),
                    label: Text('Continue from page ${challenge.lastReadPage}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onEditGoal,
                    icon: const Icon(Icons.tune_rounded),
                    label: const Text('Edit daily goal'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onEditKhatma,
                    icon: const Icon(Icons.flag_rounded),
                    label: const Text('Khatma plan'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                khatmaStatusLabel,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          );

          final ring = SizedBox(
            width: compact ? 140 : 180,
            height: compact ? 140 : 180,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: challenge.goalProgress,
                    strokeWidth: compact ? 10 : 12,
                    backgroundColor: scheme.surface.withValues(alpha: 0.45),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '${(challenge.goalProgress * 100).round()}%',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text('Today', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                details,
                const SizedBox(height: 20),
                Center(child: ring),
              ],
            );
          }

          return Row(
            children: <Widget>[
              Expanded(child: details),
              const SizedBox(width: 24),
              ring,
            ],
          );
        },
      ),
    );
  }
}
