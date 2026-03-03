import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_data.dart';
import '../core/app_types.dart';
import '../widgets/prayer_ui.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  DhikrCategory _category = DhikrCategory.morning;

  @override
  Widget build(BuildContext context) {
    final filtered = adhkarEntries.where((entry) => entry.category == _category).toList();
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: PrayerLayout.pagePadding(context),
      children: <Widget>[
        PrayerPageBody(
          children: <Widget>[
            Reveal(
              child: PrayerPageHeader(
                eyebrow: 'Adhkar collection',
                title: 'Short forms, strong structure, calm presentation',
                subtitle:
                    'A focused set of remembrance cards for morning, evening, travel, and sleep with Arabic text kept visually prominent.',
                trailing: PrayerBadge(
                  label: '${filtered.length} items',
                  icon: Icons.auto_stories_rounded,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Reveal(
              delay: const Duration(milliseconds: 90),
              child: PrayerPanel(
                accent: scheme.secondary,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    scheme.secondaryContainer.withValues(alpha: 0.86),
                    scheme.surface.withValues(alpha: 0.9),
                    scheme.primaryContainer.withValues(alpha: 0.72),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Choose a moment', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: DhikrCategory.values.map((category) {
                        return ChoiceChip(
                          selected: _category == category,
                          label: Text(category.label),
                          onSelected: (_) => setState(() => _category = category),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            SectionTitle(
              title: _category.label,
              subtitle: 'Readable cards with repetition counts and quick references.',
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1080 ? 2 : 1;
                final rows = <Widget>[];

                for (var index = 0; index < filtered.length; index += columns) {
                  final slice = filtered.skip(index).take(columns).toList();
                  final cards = List<Widget>.generate(slice.length, (innerIndex) {
                    final entry = slice[innerIndex];
                    final tint = switch (_category) {
                      DhikrCategory.morning => scheme.primaryContainer,
                      DhikrCategory.evening => scheme.secondaryContainer,
                      DhikrCategory.travel => scheme.tertiaryContainer,
                      DhikrCategory.sleep => scheme.primaryContainer.withValues(alpha: 0.9),
                    };

                    return Expanded(
                      child: Reveal(
                        delay: Duration(milliseconds: 40 * (index + innerIndex)),
                        child: PrayerPanel(
                          accent: tint,
                          gradient: LinearGradient(
                            colors: <Color>[
                              tint.withValues(alpha: 0.58),
                              scheme.surface.withValues(alpha: 0.88),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      entry.title,
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  PrayerBadge(
                                    label: '${entry.repetitions}x',
                                    tint: tint,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Text(
                                  entry.arabic,
                                  style: GoogleFonts.amiri(
                                    fontSize: 30,
                                    height: 1.92,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                entry.transliteration,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 10),
                              Text(entry.translation, style: Theme.of(context).textTheme.bodyLarge),
                              const SizedBox(height: 12),
                              PrayerBadge(
                                label: entry.reference,
                                icon: Icons.library_books_rounded,
                                tint: Theme.of(context).colorScheme.surface,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  });

                  rows.add(
                    Padding(
                      padding: EdgeInsets.only(bottom: index + columns >= filtered.length ? 0 : 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (var i = 0; i < cards.length; i++) ...<Widget>[
                            cards[i],
                            if (i != cards.length - 1) const SizedBox(width: 14),
                          ],
                          if (cards.length == 1 && columns == 2) const Expanded(child: SizedBox()),
                        ],
                      ),
                    ),
                  );
                }

                return Column(children: rows);
              },
            ),
          ],
        ),
      ],
    );
  }
}
