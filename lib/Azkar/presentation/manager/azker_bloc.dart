import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'azker_event.dart';
part 'azker_state.dart';

class AzkerBloc extends Bloc<AzkerEvent, AzkerState> {
  AzkerBloc() : super(AzkerInitial()) {
    on<AzkerEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
