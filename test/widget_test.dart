import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:prayerapp/app.dart';
import 'package:prayerapp/core/app_controller.dart';
import 'package:prayerapp/core/quran_playback_state.dart';
import 'package:prayerapp/widgets/quran_mini_player.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('splash shell renders before bootstrap completes', (tester) async {
    final controller = AppController();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: const PrayerApp(),
      ),
    );

    expect(find.text('Manarah'), findsOneWidget);
    expect(find.text('Preparing prayer schedule'), findsAtLeastNWidgets(1));
  });

  testWidgets('quran mini player shows explicit playback controls', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuranMiniPlayer(
            playbackState: const QuranPlaybackState(
              mode: QuranPlaybackMode.surah,
              currentSurah: 1,
              currentVerse: 3,
              currentPage: 1,
              queueLength: 7,
              currentQueueIndex: 2,
              isPlaying: true,
              isLoading: false,
              canSeekNext: true,
              canSeekPrevious: true,
              error: null,
            ),
            reciterLabel: 'Mishary Alafasy',
            onTogglePlayback: () {},
            onStop: () {},
            onNext: () {},
            onPrevious: () {},
            onClose: () {},
          ),
        ),
      ),
    );

    expect(find.text('Playing now'), findsOneWidget);
    expect(find.byTooltip('Stop'), findsOneWidget);
    expect(find.byTooltip('Next ayah'), findsOneWidget);
    expect(find.text('Ayah 3 • Page 1'), findsOneWidget);
  });
}
