import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran/quran.dart' as quran;

import '../core/app_controller.dart';
import '../core/companion_models.dart';
import '../core/app_types.dart';
import '../widgets/prayer_ui.dart';
import '../widgets/quran_journey_header.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late final TextEditingController _searchController;
  final Map<String, GlobalKey> _verseKeys = <String, GlobalKey>{};
  String? _lastAutoFollowTarget;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final challenge = controller.quranChallenge;
    final pagesPerDay = challenge.khatmaPlan.pagesPerDayFor(
      challenge.lastReadPage,
      controller.currentLocalDateTime,
    );
    final khatmaStatus = switch (challenge.khatmaPlan.statusFor(
      currentPage: challenge.lastReadPage,
      now: controller.currentLocalDateTime,
    )) {
      KhatmaProgressStatus.inactive => 'Set a target date when you want the app to pace a khatma for you.',
      KhatmaProgressStatus.ahead => 'Your current reading is ahead of the khatma pace.',
      KhatmaProgressStatus.onTrack => 'Your reading is on track for the selected khatma date.',
      KhatmaProgressStatus.behind => 'The khatma plan is behind. Increase the daily pace or move the target date.',
    };

    return ListView(
      padding: PrayerLayout.pagePadding(context),
      children: <Widget>[
        PrayerPageBody(
          children: <Widget>[
            Reveal(
              child: PrayerPageHeader(
                eyebrow: 'Quran',
                title: 'A daily journey, a readable reader, and an explicit player',
                subtitle:
                    'Pages can drive the daily habit, surahs stay available for study, and playback never hides what is currently active.',
                trailing: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    PrayerBadge(
                      label: controller.settings.reciter.label,
                      icon: Icons.record_voice_over_rounded,
                    ),
                    if (controller.playbackState.hasActiveItem)
                      PrayerBadge(
                        label: controller.playbackState.isPlaying
                            ? 'Audio playing'
                            : controller.playbackState.isLoading
                                ? 'Audio loading'
                                : 'Audio paused',
                        icon: controller.playbackState.isPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.pause_circle_outline_rounded,
                        tint: Theme.of(context).colorScheme.secondaryContainer,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Reveal(
              delay: const Duration(milliseconds: 80),
              child: QuranJourneyHeader(
                challenge: challenge,
                pagesPerDay: pagesPerDay,
                khatmaStatusLabel: khatmaStatus,
                onContinue: controller.openContinueReading,
                onEditGoal: () => _showGoalPicker(context, controller),
                onEditKhatma: () => _showKhatmaPicker(context, controller),
              ),
            ),
            const SizedBox(height: 18),
            Reveal(
              delay: const Duration(milliseconds: 120),
              child: PrayerPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SegmentedButton<QuranViewMode>(
                      showSelectedIcon: false,
                      segments: QuranViewMode.values
                          .map(
                            (mode) => ButtonSegment<QuranViewMode>(
                              value: mode,
                              label: Text(mode.label),
                            ),
                          )
                          .toList(),
                      selected: <QuranViewMode>{controller.selectedQuranView},
                      onSelectionChanged: (selection) async {
                        final mode = selection.first;
                        if (mode == QuranViewMode.continueReading) {
                          await controller.openContinueReading();
                        } else {
                          controller.setSelectedQuranView(mode);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      child: switch (controller.selectedQuranView) {
                        QuranViewMode.continueReading => _PageReader(
                            key: const ValueKey<String>('continue'),
                            controller: controller,
                            page: challenge.lastReadPage,
                            title: 'Continue from your last page',
                            verseKeys: _verseKeys,
                            onAutoFollowTarget: _handleAutoFollowTarget,
                            showPageHeader: false,
                          ),
                        QuranViewMode.byPage => _PageReader(
                            key: const ValueKey<String>('page'),
                            controller: controller,
                            page: controller.selectedPage,
                            title: 'Read by page',
                            verseKeys: _verseKeys,
                            onAutoFollowTarget: _handleAutoFollowTarget,
                            showPageHeader: true,
                          ),
                        QuranViewMode.bySurah => _SurahReader(
                            key: const ValueKey<String>('surah'),
                            controller: controller,
                            verseKeys: _verseKeys,
                            onAutoFollowTarget: _handleAutoFollowTarget,
                          ),
                        QuranViewMode.search => _SearchReader(
                            key: const ValueKey<String>('search'),
                            controller: controller,
                            searchController: _searchController,
                          ),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleAutoFollowTarget(String? target) {
    if (!mounted || target == null || target == _lastAutoFollowTarget) {
      return;
    }
    final key = _verseKeys[target];
    if (key?.currentContext == null) {
      return;
    }
    _lastAutoFollowTarget = target;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (key?.currentContext != null) {
        final disableAnimations = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        Scrollable.ensureVisible(
          key!.currentContext!,
          duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: 0.18,
        );
      }
    });
  }

  Future<void> _showGoalPicker(BuildContext context, AppController controller) async {
    var goal = controller.settings.dailyPageGoal.toDouble();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Daily page goal', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    '${goal.round()} pages per day',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Slider(
                    min: 1,
                    max: 20,
                    divisions: 19,
                    value: goal,
                    label: '${goal.round()}',
                    onChanged: (value) => setState(() => goal = value),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () async {
                      await controller.setDailyPageGoal(goal.round());
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text('Save goal'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showKhatmaPicker(BuildContext context, AppController controller) async {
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
  }
}

class _PageReader extends StatelessWidget {
  const _PageReader({
    required this.controller,
    required this.page,
    required this.title,
    required this.verseKeys,
    required this.onAutoFollowTarget,
    required this.showPageHeader,
    super.key,
  });

  final AppController controller;
  final int page;
  final String title;
  final Map<String, GlobalKey> verseKeys;
  final ValueChanged<String?> onAutoFollowTarget;
  final bool showPageHeader;

  @override
  Widget build(BuildContext context) {
    final pageData = quran.getPageData(page);
    final playback = controller.playbackState;
    final activeId = playback.hasActiveItem
        ? 'v:${playback.currentSurah}:${playback.currentVerse}'
        : null;
    if (controller.settings.autoFollowPlayback) {
      onAutoFollowTarget(activeId);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (showPageHeader) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
              IconButton.filledTonal(
                tooltip: 'Previous page',
                onPressed: page > 1 ? () => controller.stepPage(-1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.75),
                ),
                child: Text('Page $page'),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Next page',
                onPressed: page < quran.totalPagesCount ? () => controller.stepPage(1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ] else ...<Widget>[
          SectionTitle(
            title: title,
            subtitle: 'Page $page • ${controller.quranChallenge.pagesCompletedToday} pages completed today',
          ),
          const SizedBox(height: 14),
        ],
        ...pageData.map<Widget>((segment) {
          final surah = (segment as Map)['surah'] as int;
          final start = segment['start'] as int;
          final end = segment['end'] as int;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: PrayerPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(quran.getSurahNameEnglish(surah), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    quran.getSurahNameArabic(surah),
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.amiri(
                      fontSize: 24,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List<Widget>.generate(end - start + 1, (index) {
                    final verse = start + index;
                    return _AyahCard(
                      key: verseKeys.putIfAbsent('v:$surah:$verse', GlobalKey.new),
                      controller: controller,
                      surah: surah,
                      verse: verse,
                    );
                  }),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _SurahReader extends StatelessWidget {
  const _SurahReader({
    required this.controller,
    required this.verseKeys,
    required this.onAutoFollowTarget,
    super.key,
  });

  final AppController controller;
  final Map<String, GlobalKey> verseKeys;
  final ValueChanged<String?> onAutoFollowTarget;

  @override
  Widget build(BuildContext context) {
    final playback = controller.playbackState;
    if (controller.settings.autoFollowPlayback && playback.hasActiveItem) {
      onAutoFollowTarget('v:${playback.currentSurah}:${playback.currentVerse}');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: controller.selectedSurah,
                decoration: const InputDecoration(labelText: 'Surah'),
                items: List<DropdownMenuItem<int>>.generate(
                  quran.totalSurahCount,
                  (index) => DropdownMenuItem<int>(
                    value: index + 1,
                    child: Text('${index + 1}. ${quran.getSurahNameEnglish(index + 1)}'),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) {
                    controller.selectSurah(value);
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.tonalIcon(
              onPressed: () => controller.playSurahAudio(controller.selectedSurah),
              icon: const Icon(Icons.play_circle_rounded),
              label: const Text('Play'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PrayerPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(controller.selectedSurahEnglishName, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                controller.selectedSurahArabicName,
                textDirection: TextDirection.rtl,
                style: GoogleFonts.amiri(
                  fontSize: 34,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  PrayerBadge(label: '${controller.selectedSurahVerseCount} ayat'),
                  PrayerBadge(label: 'Page ${controller.selectedSurahPage}'),
                  PrayerBadge(label: controller.selectedSurahPlace),
                ],
              ),
              const SizedBox(height: 18),
              ...List<Widget>.generate(controller.selectedSurahVerseCount, (index) {
                final verse = index + 1;
                return _AyahCard(
                  key: verseKeys.putIfAbsent('v:${controller.selectedSurah}:$verse', GlobalKey.new),
                  controller: controller,
                  surah: controller.selectedSurah,
                  verse: verse,
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchReader extends StatelessWidget {
  const _SearchReader({
    required this.controller,
    required this.searchController,
    super.key,
  });

  final AppController controller;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: searchController,
      builder: (context, value, _) {
        return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          controller: searchController,
          textInputAction: TextInputAction.search,
          onSubmitted: controller.searchQuran,
          decoration: InputDecoration(
            hintText: 'Search by surah name, Arabic text, or translation',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  onPressed: () => controller.searchQuran(searchController.text),
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
                if (value.text.isNotEmpty)
                  IconButton(
                    onPressed: () {
                      searchController.clear();
                      controller.clearSearch();
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
          ),
        ),
        if (controller.isSearching) ...<Widget>[
          const SizedBox(height: 12),
          const LinearProgressIndicator(minHeight: 4),
        ],
        const SizedBox(height: 16),
        if (controller.searchResults.isEmpty && !controller.isSearching)
          const PrayerPanel(
            child: Text('No matching ayat yet. Search by phrase, surah name, or Arabic text.'),
          )
        else
          ...List<Widget>.generate(controller.searchResults.length, (index) {
            final result = controller.searchResults[index];
            return Padding(
              padding: EdgeInsets.only(bottom: index == controller.searchResults.length - 1 ? 0 : 14),
              child: PrayerPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        PrayerBadge(label: result.surahName, icon: Icons.bookmark_rounded),
                        PrayerBadge(label: 'Ayah ${result.verse}'),
                        PrayerBadge(label: 'Page ${result.page}'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      result.arabic,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiri(
                        fontSize: 30,
                        height: 1.9,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(result.translation, style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        FilledButton.tonal(
                          onPressed: () => controller.openSearchResult(result),
                          child: const Text('Open in reader'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => controller.playVerseAudio(result.surah, result.verse),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Play verse'),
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
      },
    );
  }
}

class _AyahCard extends StatelessWidget {
  const _AyahCard({
    required this.controller,
    required this.surah,
    required this.verse,
    super.key,
  });

  final AppController controller;
  final int surah;
  final int verse;

  @override
  Widget build(BuildContext context) {
    final active = controller.playbackState.currentSurah == surah &&
        controller.playbackState.currentVerse == verse;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: (active
                  ? Theme.of(context).colorScheme.secondaryContainer
                  : Theme.of(context).colorScheme.surface)
              .withValues(alpha: 0.72),
          border: Border.all(
            color: active
                ? Theme.of(context).colorScheme.secondary.withValues(alpha: 0.35)
                : Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                PrayerBadge(
                  label: 'Ayah $verse',
                  tint: active
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).colorScheme.primaryContainer,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Play verse',
                  onPressed: () => controller.playVerseAudio(surah, verse),
                  icon: const Icon(Icons.play_arrow_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              quran.getVerse(surah, verse),
              textDirection: TextDirection.rtl,
              style: GoogleFonts.amiri(
                fontSize: 30,
                height: 1.9,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              quran.getVerseTranslation(
                surah,
                verse,
                translation: controller.settings.translation.toQuran(),
              ),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
