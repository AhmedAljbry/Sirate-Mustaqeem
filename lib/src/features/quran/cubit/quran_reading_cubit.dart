import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class QuranReadingState extends Equatable {
  final String? lastMode; // 'surah' | 'juz'
  final int? lastSurahId;
  final int? lastJuzId;
  final int? lastAyatId;
  final int? lastPage;
  final int? bookmarkedPage;

  const QuranReadingState({
    this.lastMode,
    this.lastSurahId,
    this.lastJuzId,
    this.lastAyatId,
    this.lastPage,
    this.bookmarkedPage,
  });

  bool get hasLastReading =>
      (lastMode == 'page' && lastPage != null) ||
      bookmarkedPage != null ||
      (lastMode != null &&
          lastAyatId != null &&
          (lastSurahId != null || lastJuzId != null));

  @override
  List<Object?> get props => [
    lastMode,
    lastSurahId,
    lastJuzId,
    lastAyatId,
    lastPage,
    bookmarkedPage,
  ];
}

class QuranReadingCubit extends HydratedCubit<QuranReadingState> {
  QuranReadingCubit() : super(const QuranReadingState());

  void saveSurahReading({required int surahId, required int ayatId}) {
    emit(
      QuranReadingState(
        lastMode: 'surah',
        lastSurahId: surahId,
        lastJuzId: null,
        lastAyatId: ayatId,
        lastPage: state.lastPage,
        bookmarkedPage: state.bookmarkedPage,
      ),
    );
  }

  void saveJuzReading({required int juzId, required int ayatId}) {
    emit(
      QuranReadingState(
        lastMode: 'juz',
        lastSurahId: null,
        lastJuzId: juzId,
        lastAyatId: ayatId,
        lastPage: state.lastPage,
        bookmarkedPage: state.bookmarkedPage,
      ),
    );
  }

  void savePageReading({required int page}) {
    emit(
      QuranReadingState(
        lastMode: 'page',
        lastPage: page,
        bookmarkedPage: state.bookmarkedPage,
      ),
    );
  }

  void togglePageBookmark({required int page}) {
    if (page < 1 || page > 604) return;
    emit(
      QuranReadingState(
        lastMode: state.lastMode,
        lastSurahId: state.lastSurahId,
        lastJuzId: state.lastJuzId,
        lastAyatId: state.lastAyatId,
        lastPage: state.lastPage,
        bookmarkedPage: state.bookmarkedPage == page ? null : page,
      ),
    );
  }

  void reset() {
    emit(const QuranReadingState());
  }

  @override
  QuranReadingState? fromJson(Map<String, dynamic> json) {
    try {
      final lastMode = json['lastMode']?.toString();
      final lastSurahId = json['lastSurahId'] as int?;
      final lastJuzId = json['lastJuzId'] as int?;
      final lastAyatId = json['lastAyatId'] as int?;
      final lastPage = json['lastPage'] as int?;
      final rawBookmarkedPage = json['bookmarkedPage'] as int?;
      final bookmarkedPage =
          rawBookmarkedPage != null &&
              rawBookmarkedPage >= 1 &&
              rawBookmarkedPage <= 604
          ? rawBookmarkedPage
          : null;

      if (lastMode == 'page' && lastPage != null) {
        return QuranReadingState(
          lastMode: 'page',
          lastPage: lastPage,
          bookmarkedPage: bookmarkedPage,
        );
      }

      if (lastMode == null || lastAyatId == null) {
        return QuranReadingState(bookmarkedPage: bookmarkedPage);
      }

      return QuranReadingState(
        lastMode: lastMode,
        lastSurahId: lastSurahId,
        lastJuzId: lastJuzId,
        lastAyatId: lastAyatId,
        lastPage: lastPage,
        bookmarkedPage: bookmarkedPage,
      );
    } catch (_) {
      return const QuranReadingState();
    }
  }

  @override
  Map<String, dynamic>? toJson(QuranReadingState state) {
    if (!state.hasLastReading) return null;

    return {
      'lastMode': state.lastMode,
      'lastSurahId': state.lastSurahId,
      'lastJuzId': state.lastJuzId,
      'lastAyatId': state.lastAyatId,
      if (state.lastPage != null) 'lastPage': state.lastPage,
      if (state.bookmarkedPage != null) 'bookmarkedPage': state.bookmarkedPage,
    };
  }
}
