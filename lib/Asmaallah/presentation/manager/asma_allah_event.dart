part of 'asma_allah_bloc.dart';

/// Base class for all Asma Allah BLoC events.
sealed class BaseAsmaAllahEvent extends Equatable {
  const BaseAsmaAllahEvent();

  @override
  List<Object> get props => [];
}

/// Event to fetch Asma Allah data.
class GetAsmaAllahEvent extends BaseAsmaAllahEvent {
  const GetAsmaAllahEvent();
}

/// Event to fetch Quran Duas.
class GetQuranDuaEvent extends BaseAsmaAllahEvent {
  const GetQuranDuaEvent();
}

/// Event to fetch Tasbih data.
class GetTasbihEvent extends BaseAsmaAllahEvent {
  const GetTasbihEvent();
}

/// Event to increment a Tasbih counter by its ID.
class IncrementTasbihEvent extends BaseAsmaAllahEvent {
  final IncrementTasbihParams  params;

  const IncrementTasbihEvent({required this.params});

  @override
  List<Object> get props => [params];
}
