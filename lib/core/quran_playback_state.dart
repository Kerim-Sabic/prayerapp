enum QuranPlaybackMode { idle, verse, surah }

class QuranPlaybackItem {
  const QuranPlaybackItem({
    required this.surah,
    required this.verse,
    required this.page,
    required this.mode,
  });

  final int surah;
  final int verse;
  final int page;
  final QuranPlaybackMode mode;
}

class QuranPlaybackState {
  const QuranPlaybackState({
    required this.mode,
    required this.currentSurah,
    required this.currentVerse,
    required this.currentPage,
    required this.queueLength,
    required this.currentQueueIndex,
    required this.isPlaying,
    required this.isLoading,
    required this.canSeekNext,
    required this.canSeekPrevious,
    required this.error,
  });

  final QuranPlaybackMode mode;
  final int? currentSurah;
  final int? currentVerse;
  final int? currentPage;
  final int queueLength;
  final int currentQueueIndex;
  final bool isPlaying;
  final bool isLoading;
  final bool canSeekNext;
  final bool canSeekPrevious;
  final String? error;

  static const QuranPlaybackState idle = QuranPlaybackState(
    mode: QuranPlaybackMode.idle,
    currentSurah: null,
    currentVerse: null,
    currentPage: null,
    queueLength: 0,
    currentQueueIndex: 0,
    isPlaying: false,
    isLoading: false,
    canSeekNext: false,
    canSeekPrevious: false,
    error: null,
  );

  bool get hasActiveItem => currentSurah != null && currentVerse != null;

  QuranPlaybackState copyWith({
    QuranPlaybackMode? mode,
    int? currentSurah,
    int? currentVerse,
    int? currentPage,
    int? queueLength,
    int? currentQueueIndex,
    bool? isPlaying,
    bool? isLoading,
    bool? canSeekNext,
    bool? canSeekPrevious,
    String? error,
    bool clearError = false,
    bool clearCurrent = false,
  }) {
    return QuranPlaybackState(
      mode: mode ?? this.mode,
      currentSurah: clearCurrent ? null : currentSurah ?? this.currentSurah,
      currentVerse: clearCurrent ? null : currentVerse ?? this.currentVerse,
      currentPage: clearCurrent ? null : currentPage ?? this.currentPage,
      queueLength: queueLength ?? this.queueLength,
      currentQueueIndex: currentQueueIndex ?? this.currentQueueIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      canSeekNext: canSeekNext ?? this.canSeekNext,
      canSeekPrevious: canSeekPrevious ?? this.canSeekPrevious,
      error: clearError ? null : error ?? this.error,
    );
  }
}

abstract class QuranPlaybackCoordinator {
  QuranPlaybackState get playbackState;
  Future<void> playVerseAudio(int surah, int verse);
  Future<void> playSurahAudio(int surah, {int startVerse = 1});
  Future<void> togglePlayback();
  Future<void> stopAudio();
  Future<void> dismissPlayer();
  Future<void> playNext();
  Future<void> playPrevious();
}
