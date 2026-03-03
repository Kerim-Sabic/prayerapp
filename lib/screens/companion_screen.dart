import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../core/app_data.dart';
import '../core/companion_models.dart';
import '../core/app_types.dart';
import '../core/shell_navigation_scope.dart';
import '../widgets/companion_tabs.dart';
import '../widgets/prayer_ui.dart';

class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key});

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  DhikrCategory _selectedDhikrCategory = DhikrCategory.morning;
  final Map<String, int> _adhkarCounts = <String, int>{};

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final navigation = ShellNavigationScope.maybeOf(context);

    return ListView(
      padding: PrayerLayout.pagePadding(context),
      children: <Widget>[
        PrayerPageBody(
          children: <Widget>[
            Reveal(
              child: PrayerPageHeader(
                eyebrow: 'Companion',
                title: 'A focused worship toolkit around today, not a dump of extra utilities',
                subtitle:
                    'Adhkar, tasbih, khatma planning, and fasting stay grouped in one secondary space without taking over the main app shell.',
                trailing: PrayerBadge(
                  label: controller.selectedCompanionSection.label,
                  icon: Icons.dashboard_customize_rounded,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Reveal(
              delay: const Duration(milliseconds: 90),
              child: PrayerPanel(
                child: CompanionTabs(
                  selected: controller.selectedCompanionSection,
                  onSelected: controller.setCompanionSection,
                ),
              ),
            ),
            const SizedBox(height: 22),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              child: switch (controller.selectedCompanionSection) {
                CompanionSection.adhkar => _AdhkarSection(
                    key: const ValueKey<String>('adhkar'),
                    selectedCategory: _selectedDhikrCategory,
                    counts: _adhkarCounts,
                    onCategorySelected: (category) {
                      setState(() => _selectedDhikrCategory = category);
                    },
                    onIncrement: (id) {
                      setState(() {
                        _adhkarCounts[id] = (_adhkarCounts[id] ?? 0) + 1;
                      });
                    },
                  ),
                CompanionSection.tasbih => _TasbihSection(
                    key: const ValueKey<String>('tasbih'),
                    controller: controller,
                  ),
                CompanionSection.khatma => _KhatmaSection(
                    key: const ValueKey<String>('khatma'),
                    controller: controller,
                    onContinue: navigation == null
                        ? null
                        : () {
                            navigation.goTo(2);
                            controller.openContinueReading();
                          },
                  ),
                CompanionSection.fasting => _FastingSection(
                    key: const ValueKey<String>('fasting'),
                    controller: controller,
                  ),
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _AdhkarSection extends StatelessWidget {
  const _AdhkarSection({
    required this.selectedCategory,
    required this.counts,
    required this.onCategorySelected,
    required this.onIncrement,
    super.key,
  });

  final DhikrCategory selectedCategory;
  final Map<String, int> counts;
  final ValueChanged<DhikrCategory> onCategorySelected;
  final ValueChanged<String> onIncrement;

  @override
  Widget build(BuildContext context) {
    final filtered = adhkarEntries.where((entry) => entry.category == selectedCategory).toList();
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PrayerPanel(
          gradient: LinearGradient(
            colors: <Color>[
              scheme.secondaryContainer.withValues(alpha: 0.82),
              scheme.surface.withValues(alpha: 0.9),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(
                title: 'Adhkar',
                subtitle: 'Arabic stays visually dominant while repetition stays tangible.',
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: DhikrCategory.values.map((category) {
                  return ChoiceChip(
                    selected: selectedCategory == category,
                    label: Text(category.label),
                    onSelected: (_) => onCategorySelected(category),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List<Widget>.generate(filtered.length, (index) {
          final entry = filtered[index];
          final key = '${entry.category.name}:${entry.title}';
          final progress = counts[key] ?? 0;
          return Padding(
            padding: EdgeInsets.only(bottom: index == filtered.length - 1 ? 0 : 14),
            child: PrayerPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(entry.title, style: Theme.of(context).textTheme.titleLarge),
                      ),
                      PrayerBadge(
                        label: '$progress/${entry.repetitions}',
                        tint: scheme.primaryContainer,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Directionality(
                    textDirection: ui.TextDirection.rtl,
                    child: Text(
                      entry.arabic,
                      style: GoogleFonts.amiri(
                        fontSize: 31,
                        height: 1.95,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(entry.transliteration, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 10),
                  Text(entry.translation, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      PrayerBadge(
                        label: entry.reference,
                        icon: Icons.library_books_rounded,
                        tint: scheme.surface,
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => onIncrement(key),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Count one'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _TasbihSection extends StatelessWidget {
  const _TasbihSection({
    required this.controller,
    super.key,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final state = controller.tasbihState;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PrayerPanel(
          gradient: LinearGradient(
            colors: <Color>[
              scheme.primaryContainer.withValues(alpha: 0.86),
              scheme.surface.withValues(alpha: 0.9),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(
                title: 'Tasbih',
                subtitle: 'A tactile counter with saved phrase, recent sessions, and a quiet finish state.',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: state.selectedPhrase,
                decoration: const InputDecoration(labelText: 'Phrase'),
                items: AppController.tasbihPhrases
                    .map(
                      (phrase) => DropdownMenuItem<String>(
                        value: phrase,
                        child: Text(phrase),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.selectTasbihPhrase(value);
                  }
                },
              ),
              const SizedBox(height: 20),
              Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(200),
                  onTap: () async {
                    HapticFeedback.lightImpact();
                    await controller.incrementTasbih();
                  },
                  child: Container(
                    width: 260,
                    height: 260,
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
                          color: scheme.shadow.withValues(alpha: 0.16),
                          blurRadius: 24,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          '${state.currentCount}',
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: scheme.onPrimary,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.selectedPhrase,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: scheme.onPrimary,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap to count',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onPrimary.withValues(alpha: 0.9),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: controller.completeTasbihSession,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Finish session'),
                  ),
                  OutlinedButton.icon(
                    onPressed: controller.resetTasbih,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Reset'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrayerPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(
                title: 'Recent sessions',
                subtitle: 'The latest completed tasbih rounds stay visible for continuity.',
              ),
              const SizedBox(height: 14),
              if (state.recentSessions.isEmpty)
                Text(
                  'No tasbih sessions have been completed yet.',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else
                ...List<Widget>.generate(state.recentSessions.length, (index) {
                  final session = state.recentSessions[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: index == state.recentSessions.length - 1 ? 0 : 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            session.phrase,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        Text(
                          '${session.count}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('d MMM, HH:mm').format(session.completedAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}

class _KhatmaSection extends StatelessWidget {
  const _KhatmaSection({
    required this.controller,
    required this.onContinue,
    super.key,
  });

  final AppController controller;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final challenge = controller.quranChallenge;
    final pagesPerDay = challenge.khatmaPlan.pagesPerDayFor(
      challenge.lastReadPage,
      controller.currentLocalDateTime,
    );
    final status = challenge.khatmaPlan.statusFor(
      currentPage: challenge.lastReadPage,
      now: controller.currentLocalDateTime,
    );
    final statusLabel = switch (status) {
      KhatmaProgressStatus.inactive => 'Set a target date to calculate a live pages-per-day pace.',
      KhatmaProgressStatus.ahead => 'You are ahead of the current khatma pace.',
      KhatmaProgressStatus.onTrack => 'Your reading is on track for the selected khatma date.',
      KhatmaProgressStatus.behind => 'The plan is slipping. Increase the daily pace or move the target date.',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PrayerPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(
                title: 'Khatma planner',
                subtitle: 'Tie the Quran journey to a completion date without noisy gamification.',
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  PrayerBadge(
                    label: 'Current page ${challenge.lastReadPage}',
                    icon: Icons.book_rounded,
                  ),
                  PrayerBadge(
                    label: challenge.khatmaPlan.targetDate == null
                        ? 'No target date'
                        : DateFormat('d MMM y').format(challenge.khatmaPlan.targetDate!),
                    icon: Icons.event_rounded,
                  ),
                  if (challenge.khatmaPlan.isActive)
                    PrayerBadge(
                      label: '$pagesPerDay pages/day',
                      icon: Icons.speed_rounded,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(statusLabel, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () async {
                      final selected = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        initialDate: controller.quranChallenge.khatmaPlan.targetDate ??
                            DateTime.now().add(const Duration(days: 30)),
                      );
                      if (selected != null) {
                        await controller.setKhatmaTargetDate(selected);
                      }
                    },
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: const Text('Choose target date'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.setKhatmaTargetDate(null),
                    icon: const Icon(Icons.clear_rounded),
                    label: const Text('Clear plan'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onContinue,
                    icon: const Icon(Icons.menu_book_rounded),
                    label: const Text('Continue reading'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FastingSection extends StatelessWidget {
  const _FastingSection({
    required this.controller,
    super.key,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final suggestions = controller.upcomingFastSuggestions();
    final logs = controller.fastingState.logs.reversed.take(8).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PrayerPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(
                title: 'Fasting',
                subtitle: 'Basic Ramadan context, Sunnah opportunities, and local fast logging.',
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  PrayerBadge(
                    label: controller.hijriDateLabel,
                    icon: Icons.calendar_today_rounded,
                  ),
                  if (controller.ramadanDay != null)
                    PrayerBadge(
                      label: 'Ramadan day ${controller.ramadanDay}',
                      icon: Icons.nightlight_round_rounded,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text('Upcoming opportunities', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              ...List<Widget>.generate(suggestions.length, (index) {
                final entry = suggestions[index];
                final existing = controller.fastingState.logs.firstWhere(
                  (log) => log.label == entry.label && log.date == entry.date,
                  orElse: () => entry,
                );
                return CheckboxListTile(
                  value: existing.completed,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(entry.label),
                  subtitle: Text(DateFormat('EEEE, d MMM').format(entry.date)),
                  onChanged: (_) => controller.toggleFastLog(entry.date, entry.label),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrayerPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(
                title: 'Recent fast log',
                subtitle: 'A bounded local history for the last completed or planned entries.',
              ),
              const SizedBox(height: 14),
              if (logs.isEmpty)
                Text(
                  'No fasting entries have been logged yet.',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else
                ...List<Widget>.generate(logs.length, (index) {
                  final entry = logs[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: index == logs.length - 1 ? 0 : 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(child: Text(entry.label)),
                        Text(
                          DateFormat('d MMM y').format(entry.date),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          entry.completed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          size: 18,
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
