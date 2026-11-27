part of 'quran_audio_bloc.dart';

enum QuranAudioStatus { idle, loading, playing, paused, stopped, error }

enum QuranAudioMode { none, ayah, surah, page, playlist, juz }

class QuranAudioState extends Equatable {
  final QuranAudioStatus status;
  final QuranAudioMode mode;
  final int? currentSurahId;
  final int? currentJuzId;
  final int? currentAyatId;
  final List<int> playlistAyatIds;
  final String? errorMessage;

  const QuranAudioState({
    this.status = QuranAudioStatus.idle,
    this.mode = QuranAudioMode.none,
    this.currentSurahId,
    this.currentJuzId,
    this.currentAyatId,
    this.playlistAyatIds = const [],
    this.errorMessage,
  });

  QuranAudioState copyWith({
    QuranAudioStatus? status,
    QuranAudioMode? mode,
    int? currentSurahId,
    int? currentJuzId,
    bool clearCurrentJuzId = false,
    int? currentAyatId,
    List<int>? playlistAyatIds,
    String? errorMessage,
  }) {
    return QuranAudioState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      currentSurahId: currentSurahId ?? this.currentSurahId,
      currentJuzId: clearCurrentJuzId
          ? null
          : currentJuzId ?? this.currentJuzId,
      currentAyatId: currentAyatId ?? this.currentAyatId,
      playlistAyatIds: playlistAyatIds ?? this.playlistAyatIds,
      errorMessage: errorMessage,
    );
  }

  bool get isActive =>
      status == QuranAudioStatus.loading ||
      status == QuranAudioStatus.playing ||
      status == QuranAudioStatus.paused;

  @override
  List<Object?> get props => [
    status,
    mode,
    currentSurahId,
    currentJuzId,
    currentAyatId,
    playlistAyatIds,
    errorMessage,
  ];
}
