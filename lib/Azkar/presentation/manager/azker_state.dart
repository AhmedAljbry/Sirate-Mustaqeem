part of 'azker_bloc.dart';

sealed class AzkerState extends Equatable {
  const AzkerState();
}

final class AzkerInitial extends AzkerState {
  @override
  List<Object> get props => [];
}
