import 'package:flutter_bloc/flutter_bloc.dart';

/// Tracks the active destination inside the Quran feature.
class QuranSectionCubit extends Cubit<int> {
  QuranSectionCubit() : super(1);

  int selectedAudioSurahId = 1;

  void select(int index) {
    if (index < 0 || index > 2 || index == state) return;
    emit(index);
  }

  void selectAudioSurah(int surahId) {
    if (surahId < 1 || surahId > 114) return;
    selectedAudioSurahId = surahId;
  }
}
