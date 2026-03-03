import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;

import '../core/quran_playback_state.dart';
import 'prayer_ui.dart';

class QuranMiniPlayer extends StatelessWidget {
  const QuranMiniPlayer({
    required this.playbackState,
    required this.reciterLabel,
    required this.onTogglePlayback,
    required this.onStop,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
    this.compact = false,
    super.key,
  });

  final QuranPlaybackState playbackState;
  final String reciterLabel;
  final VoidCallback onTogglePlayback;
  final VoidCallback onStop;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onClose;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (!playbackState.hasActiveItem) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;
    final surah = playbackState.currentSurah!;
    final verse = playbackState.currentVerse!;
    final page = playbackState.currentPage ?? quran.getPageNumber(surah, verse);

    return PrayerPanel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      accent: scheme.primary,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          scheme.surface.withValues(alpha: 0.94),
          scheme.primaryContainer.withValues(alpha: 0.7),
        ],
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _MiniPlayerMeta(
                  surah: surah,
                  verse: verse,
                  page: page,
                  reciterLabel: reciterLabel,
                  playbackState: playbackState,
                ),
                const SizedBox(height: 12),
                _MiniPlayerControls(
                  playbackState: playbackState,
                  onTogglePlayback: onTogglePlayback,
                  onStop: onStop,
                  onNext: onNext,
                  onPrevious: onPrevious,
                  onClose: onClose,
                ),
              ],
            )
          : Row(
              children: <Widget>[
                Expanded(
                  child: _MiniPlayerMeta(
                    surah: surah,
                    verse: verse,
                    page: page,
                    reciterLabel: reciterLabel,
                    playbackState: playbackState,
                  ),
                ),
                const SizedBox(width: 18),
                _MiniPlayerControls(
                  playbackState: playbackState,
                  onTogglePlayback: onTogglePlayback,
                  onStop: onStop,
                  onNext: onNext,
                  onPrevious: onPrevious,
                  onClose: onClose,
                ),
              ],
            ),
    );
  }
}

class _MiniPlayerMeta extends StatelessWidget {
  const _MiniPlayerMeta({
    required this.surah,
    required this.verse,
    required this.page,
    required this.reciterLabel,
    required this.playbackState,
  });

  final int surah;
  final int verse;
  final int page;
  final String reciterLabel;
  final QuranPlaybackState playbackState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            PrayerBadge(
              label: playbackState.mode == QuranPlaybackMode.surah ? 'Surah queue' : 'Single ayah',
              icon: Icons.graphic_eq_rounded,
            ),
            PrayerBadge(
              label: reciterLabel,
              icon: Icons.record_voice_over_rounded,
              tint: Theme.of(context).colorScheme.secondaryContainer,
            ),
            PrayerBadge(
              label: playbackState.isPlaying
                  ? 'Playing now'
                  : playbackState.isLoading
                      ? 'Loading audio'
                      : 'Paused',
              icon: playbackState.isPlaying
                  ? Icons.graphic_eq_rounded
                  : playbackState.isLoading
                      ? Icons.download_rounded
                      : Icons.pause_circle_outline_rounded,
              tint: Theme.of(context).colorScheme.primaryContainer,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          quran.getSurahNameEnglish(surah),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'Ayah $verse • Page $page',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (playbackState.isLoading) ...<Widget>[
          const SizedBox(height: 10),
          const LinearProgressIndicator(minHeight: 4),
        ],
      ],
    );
  }
}

class _MiniPlayerControls extends StatelessWidget {
  const _MiniPlayerControls({
    required this.playbackState,
    required this.onTogglePlayback,
    required this.onStop,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
  });

  final QuranPlaybackState playbackState;
  final VoidCallback onTogglePlayback;
  final VoidCallback onStop;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        IconButton.filledTonal(
          tooltip: 'Previous ayah',
          onPressed: playbackState.canSeekPrevious ? onPrevious : null,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        IconButton.filled(
          tooltip: playbackState.isPlaying ? 'Pause' : 'Play',
          onPressed: onTogglePlayback,
          icon: Icon(playbackState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
        ),
        IconButton.filledTonal(
          tooltip: 'Stop',
          onPressed: onStop,
          icon: const Icon(Icons.stop_rounded),
        ),
        IconButton.filledTonal(
          tooltip: 'Next ayah',
          onPressed: playbackState.canSeekNext ? onNext : null,
          icon: const Icon(Icons.skip_next_rounded),
        ),
        IconButton(
          tooltip: 'Close player',
          onPressed: onClose,
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }
}
