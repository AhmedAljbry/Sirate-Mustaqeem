import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muslim_data_flutter/muslim_data_flutter.dart';

import '../repository/azkar_repository.dart';
import 'azkar_categories_cubit.dart';

class AzkarItemsState extends Equatable {
  final AzkarLoadStatus status;
  final Language language;
  final int categoryId;
  final int chapterId;
  final String chapterTitle;
  final List<AzkarItem> items;
  final String? errorMessage;

  const AzkarItemsState({
    required this.status,
    required this.language,
    required this.categoryId,
    required this.chapterId,
    required this.chapterTitle,
    required this.items,
    this.errorMessage,
  });

  factory AzkarItemsState.initial({
    required int chapterId,
    required int categoryId,
    required String chapterTitle,
    required Language language,
  }) => AzkarItemsState(
    status: AzkarLoadStatus.initial,
    language: language,
    categoryId: categoryId,
    chapterId: chapterId,
    chapterTitle: chapterTitle,
    items: const [],
  );

  AzkarItemsState copyWith({
    Language? language,
    String? chapterTitle,
    AzkarLoadStatus? status,
    List<AzkarItem>? items,
    String? errorMessage,
  }) {
    return AzkarItemsState(
      status: status ?? this.status,
      language: language ?? this.language,
      categoryId: categoryId,
      chapterId: chapterId,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      items: items ?? this.items,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    language,
    categoryId,
    chapterId,
    chapterTitle,
    items,
    errorMessage,
  ];
}

class AzkarItemsCubit extends Cubit<AzkarItemsState> {
  AzkarItemsCubit({
    required int categoryId,
    required int chapterId,
    required String chapterTitle,
    required Language language,
    AzkarRepository? repository,
  }) : _repository = repository ?? AzkarRepository(),
       super(
         AzkarItemsState.initial(
           categoryId: categoryId,
           chapterId: chapterId,
           chapterTitle: chapterTitle,
           language: language,
         ),
       );

  final AzkarRepository _repository;

  Future<void> load({Language? language}) async {
    final previousLanguage = state.language;
    final nextLanguage = language ?? previousLanguage;
    emit(
      state.copyWith(
        status: AzkarLoadStatus.loading,
        language: nextLanguage,
        errorMessage: null,
      ),
    );
    try {
      String? chapterTitle;
      if (nextLanguage != previousLanguage) {
        final chapters = await _repository.getChapters(
          language: nextLanguage,
          categoryId: state.categoryId,
        );
        for (final chapter in chapters) {
          if (chapter.id == state.chapterId) {
            chapterTitle = chapter.name;
            break;
          }
        }
      }
      final items = await _repository.getItems(
        language: nextLanguage,
        chapterId: state.chapterId,
      );
      emit(
        state.copyWith(
          status: AzkarLoadStatus.loaded,
          chapterTitle: chapterTitle,
          items: items,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AzkarLoadStatus.error,
          errorMessage: 'Unable to load Azkars right now.',
        ),
      );
    }
  }
}
