import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:islamic/Asmaallah/domain/entities/Asmaallah.dart';
import 'package:islamic/Asmaallah/domain/entities/QuranDua.dart';
import 'package:islamic/Asmaallah/domain/entities/Tasbih.dart';
import 'package:islamic/Asmaallah/domain/use_cases/Increment_Tasbih_Counter_Usecase.dart';
import 'package:islamic/Asmaallah/domain/use_cases/get_asma_allah_usecase.dart';
import 'package:islamic/Asmaallah/domain/use_cases/get_quran_dua_usecase.dart';
import 'package:islamic/Asmaallah/domain/use_cases/get_tasbih_usecase.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Core/utils/enum.dart';

part 'asma_allah_event.dart';
part 'asma_allah_state.dart';


class AsmaAllahBloc extends Bloc<BaseAsmaAllahEvent, AsmaAllahState> {
  final GetAsmaAllahUsecase getAsmaAllahUsecase;
  final GetQuranDuaUsecase getQuranDuaUsecase;
  final GetTasbihUsecase getTasbihUsecase;
  final IncrementTasbihCounterUsecase incrementTasbihCounterUsecase;

  AsmaAllahBloc(
      this.getAsmaAllahUsecase,
      this.getQuranDuaUsecase,
      this.getTasbihUsecase,
      this.incrementTasbihCounterUsecase,
      ) : super(const AsmaAllahState()) {
    on<GetAsmaAllahEvent>(_onGetAsmaAllahEvent);
    on<GetQuranDuaEvent>(_onGetQuranDuaEvent);
    on<GetTasbihEvent>(_onGetTasbihEvent);
    on<IncrementTasbihEvent>(_onIncrementTasbihEvent);
  }

  FutureOr<void> _onGetAsmaAllahEvent(
      GetAsmaAllahEvent event, Emitter<AsmaAllahState> emit) async {
    print('📢 Processing GetAsmaAllahEvent');
    final result = await getAsmaAllahUsecase(const NoParameters());
    result.fold(
          (failure) {
        print('❌ GetAsmaAllahEvent failed: ${failure.message}');
        emit(state.copyWith(
          asmaAllahState: RequestState.error,
          asmaAllahMessage: failure.message,
        ));
      },
          (data) {
        print('✅ GetAsmaAllahEvent succeeded: ${data.length} items');
        emit(state.copyWith(
          asmaAllah: data,
          asmaAllahState: RequestState.loaded,
        ));
      },
    );
  }

  FutureOr<void> _onGetQuranDuaEvent(
      GetQuranDuaEvent event, Emitter<AsmaAllahState> emit) async {
    print('📢 Processing GetQuranDuaEvent');
    final result = await getQuranDuaUsecase(const NoParameters());
    result.fold(
          (failure) {
        print('❌ GetQuranDuaEvent failed: ${failure.message}');
        emit(state.copyWith(
          quranDuaState: RequestState.error,
          quranDuaMessage: failure.message,
        ));
      },
          (data) {
        print('✅ GetQuranDuaEvent succeeded: ${data.length} items');
        emit(state.copyWith(
          quranDua: data,
          quranDuaState: RequestState.loaded,
        ));
      },
    );
  }

  FutureOr<void> _onGetTasbihEvent(
      GetTasbihEvent event, Emitter<AsmaAllahState> emit) async {
    print('📢 Processing GetTasbihEvent');
    final result = await getTasbihUsecase(const NoParameters());
    result.fold(
          (failure) {
        print('❌ GetTasbihEvent failed: ${failure.message}');
        emit(state.copyWith(
          tasbihState: RequestState.error,
          tasbihMessage: failure.message,
        ));
      },
          (data) {
        print('✅ GetTasbihEvent succeeded: ${data.length} items');
        emit(state.copyWith(
          tasbih: data,
          tasbihState: RequestState.loaded,
        ));
      },
    );
  }

  FutureOr<void> _onIncrementTasbihEvent(
      IncrementTasbihEvent event, Emitter<AsmaAllahState> emit) async {
    print('📢 Processing IncrementTasbihEvent with id: ${event.params.id}');
    final result = await incrementTasbihCounterUsecase(event.params);
    result.fold(
          (failure) {
        print('❌ IncrementTasbihEvent failed: ${failure.message}');
        emit(state.copyWith(
          incrementTasbihState: RequestState.error,
          incrementTasbihMessage: failure.message,
        ));
      },
          (data) {
        print('✅ IncrementTasbihEvent succeeded: ${data.toString()}');
        emit(state.copyWith(
          incrementTasbih: data,
          incrementTasbihState: RequestState.loaded,
        ));
      },
    );
  }
}