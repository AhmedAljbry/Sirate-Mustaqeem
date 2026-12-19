import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/util/model/tasbih.dart';
import '../../data/tasbih_session_repository.dart';

part 'selected_tasbih_event.dart';
part 'selected_tasbih_state.dart';

class SelectedTasbihBloc
    extends Bloc<SelectedTasbihEvent, SelectedTasbihState> {
  SelectedTasbihBloc(
    Tasbih tasbih, {
    required Database database,
    int initialCount = 0,
  }) : _sessions = TasbihSessionRepository(database),
       super(
         SelectedTasbihState(
           tasbih,
           initialCount.clamp(0, tasbih.counter).toInt(),
         ),
       ) {
    on<SelectedTasbihEvent>((event, emit) async {
      if (event is AddCounter) {
        if (state.count < state.tasbih.counter) {
          final nextCount = state.count + 1;
          emit(SelectedTasbihState(state.tasbih, nextCount));
          await _persistCount(nextCount, startingCount: nextCount - 1);
        }
      } else if (event is CompleteCounter) {
        final target = state.tasbih.counter;
        if (state.count < target) {
          final startingCount = state.count;
          emit(SelectedTasbihState(state.tasbih, target));
          await _persistComplete(target, startingCount: startingCount);
        }
      } else if (event is ResetCounter) {
        emit(SelectedTasbihState(state.tasbih, 0));
        await _resetCount();
      }
    });
  }

  final TasbihSessionRepository _sessions;
  Future<void> _writeQueue = Future<void>.value();
  String? _activeSessionId;
  int _activeSessionCount = 0;
  int _activeSessionTargetCount = 0;

  Future<void> _persistCount(int count, {required int startingCount}) {
    return _enqueue(() async {
      final tasbih = state.tasbih;
      if (_activeSessionId == null) {
        _activeSessionTargetCount = tasbih.counter - startingCount;
        _activeSessionId = await _sessions.startSession(
          tasbih,
          targetCount: _activeSessionTargetCount,
        );
      }
      _activeSessionCount++;
      await _sessions.recordCount(
        tasbihId: tasbih.id,
        sessionId: _activeSessionId!,
        sessionCount: _activeSessionCount,
        currentCount: count,
        targetCount: _activeSessionTargetCount,
      );
      if (_activeSessionCount >= _activeSessionTargetCount) {
        _activeSessionId = null;
        _activeSessionCount = 0;
        _activeSessionTargetCount = 0;
      }
    });
  }

  Future<void> _persistComplete(int target, {required int startingCount}) {
    return _enqueue(() async {
      final tasbih = state.tasbih;
      final remaining = (target - startingCount).clamp(1, target);
      if (_activeSessionId == null) {
        _activeSessionTargetCount = remaining;
        _activeSessionId = await _sessions.startSession(
          tasbih,
          targetCount: _activeSessionTargetCount,
        );
      }
      _activeSessionCount += remaining;
      await _sessions.recordCount(
        tasbihId: tasbih.id,
        sessionId: _activeSessionId!,
        sessionCount: _activeSessionCount,
        currentCount: target,
        targetCount: _activeSessionTargetCount,
      );
      _activeSessionId = null;
      _activeSessionCount = 0;
      _activeSessionTargetCount = 0;
    });
  }

  Future<void> _resetCount() => _enqueue(() async {
    await _sessions.resetCounter(
      tasbihId: state.tasbih.id,
      sessionId: _activeSessionId,
    );
    _activeSessionId = null;
    _activeSessionCount = 0;
    _activeSessionTargetCount = 0;
  });

  Future<void> _enqueue(Future<void> Function() operation) {
    _writeQueue = _writeQueue.then((_) async {
      try {
        await operation();
      } catch (error) {
        debugPrint('Could not save Tasbih session: $error');
      }
    });
    return _writeQueue;
  }

  @override
  Future<void> close() async {
    await _writeQueue;
    final sessionId = _activeSessionId;
    if (sessionId != null) {
      await _sessions.endSession(sessionId: sessionId, status: 'partial');
      _activeSessionId = null;
      _activeSessionTargetCount = 0;
    }
    await super.close();
  }
}
