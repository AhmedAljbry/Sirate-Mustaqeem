import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sirat_e_mustaqeem/src/core/database/database_service.dart';
import 'package:sirat_e_mustaqeem/src/core/util/model/tasbih.dart';
import 'package:sirat_e_mustaqeem/src/features/tasbih/bloc/selected_tasbih/selected_tasbih_bloc.dart';
import 'package:sirat_e_mustaqeem/src/features/tasbih/data/tasbih_session_repository.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  test('saves, reloads, and resets the current Tasbih counter', () async {
    final database = _TasbihProgressDatabase();
    final tasbih = Tasbih(id: 7, name: 'ذكر', counter: 3, favorite: 0);
    final bloc = SelectedTasbihBloc(tasbih, database: database);

    final firstSave = database.nextWrite;
    final firstCount = bloc.stream.firstWhere((state) => state.count == 1);
    bloc.add(AddCounter());
    expect((await firstCount).count, 1);
    await firstSave;
    expect(await DatabaseService().getTasbihProgress(database, tasbih.id), 1);

    await bloc.close();
    final savedCount = await DatabaseService().getTasbihProgress(
      database,
      tasbih.id,
    );
    final resumedBloc = SelectedTasbihBloc(
      tasbih,
      database: database,
      initialCount: savedCount,
    );
    expect(resumedBloc.state.count, 1);

    final resetSave = database.nextWrite;
    final resetCount = resumedBloc.stream.firstWhere(
      (state) => state.count == 0,
    );
    resumedBloc.add(ResetCounter());
    expect((await resetCount).count, 0);
    await resetSave;
    expect(await DatabaseService().getTasbihProgress(database, tasbih.id), 0);
    final sessions = await database.query('tasbih_sessions');
    expect(sessions.single['status'], 'partial');
    expect(sessions.single['count'], 1);
    await resumedBloc.close();
  });

  test(
    'records a completed Tasbih session separately from saved progress',
    () async {
      final database = _TasbihProgressDatabase();
      final tasbih = Tasbih(id: 8, name: 'الحمد لله', counter: 2, favorite: 0);
      final bloc = SelectedTasbihBloc(tasbih, database: database);

      bloc.add(AddCounter());
      bloc.add(AddCounter());
      await database.waitForWrites(2);
      final sessions = await database.query('tasbih_sessions');

      expect(sessions, hasLength(1));
      expect(sessions.single['count'], 2);
      expect(sessions.single['status'], 'completed');
      expect(await DatabaseService().getTasbihProgress(database, tasbih.id), 2);
      await bloc.close();
    },
  );

  test('marks sessions interrupted after an unexpected app close', () async {
    final database = _TasbihProgressDatabase();
    await database.insert('tasbih_sessions', {
      'session_id': '7_1',
      'tasbih_id': 7,
      'tasbih_name': 'ذكر',
      'target_count': 33,
      'count': 4,
      'local_date': '2026-11-24',
      'started_at': '2026-11-24T08:00:00.000',
      'status': 'in_progress',
    });

    await TasbihSessionRepository.markInterruptedSessions(database);

    final sessions = await database.query('tasbih_sessions');
    expect(sessions.single['status'], 'interrupted');
    expect(sessions.single['ended_at'], isA<String>());
  });
}

class _TasbihProgressDatabase extends Fake implements Database {
  int? _count;
  final List<Map<String, Object?>> _sessions = [];
  int _writeCount = 0;
  final List<({int target, Completer<void> completer})> _writeWaiters = [];

  Future<void> get nextWrite => _waitForWriteCount(_writeCount + 1);

  Future<void> waitForWrites(int count) => _waitForWriteCount(count);

  Future<void> _waitForWriteCount(int target) {
    if (_writeCount >= target) return Future<void>.value();
    final completer = Completer<void>();
    _writeWaiters.add((target: target, completer: completer));
    return completer.future;
  }

  void _notifyWriteWaiters() {
    for (final waiter in _writeWaiters.toList()) {
      if (_writeCount >= waiter.target) {
        waiter.completer.complete();
        _writeWaiters.remove(waiter);
      }
    }
  }

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) async {}

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    if (table == 'tasbih_sessions') {
      return _sessions.map(Map<String, Object?>.from).toList();
    }
    if (table == 'tasbih_progress' && _count != null) {
      return [
        {'current_count': _count},
      ];
    }
    return [];
  }

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    if (table == 'tasbih_progress') {
      _count = values['current_count'] as int;
      _writeCount++;
    } else if (table == 'tasbih_sessions') {
      _sessions.add(Map<String, Object?>.from(values));
    }
    return 1;
  }

  @override
  Future<T> transaction<T>(
    Future<T> Function(Transaction txn) action, {
    bool? exclusive,
  }) async {
    final result = await action(_TasbihTransaction(this));
    _notifyWriteWaiters();
    return result;
  }

  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    if (table != 'tasbih_sessions') return 0;
    var updated = 0;
    for (final row in _sessions) {
      if (_matchesSession(row, where, whereArgs)) {
        row.addAll(values);
        updated++;
      }
    }
    return updated;
  }

  bool _matchesSession(
    Map<String, Object?> row,
    String? where,
    List<Object?>? args,
  ) {
    if (where == null) return true;
    if (where.contains('tasbih_id = ?') && row['tasbih_id'] != args?[0]) {
      return false;
    }
    if (where.contains('session_id = ?') && row['session_id'] != args?.first) {
      return false;
    }
    if (where.contains('status = ?') && row['status'] != args?.last) {
      return false;
    }
    return true;
  }
}

class _TasbihTransaction extends Fake implements Transaction {
  _TasbihTransaction(this.database);

  final _TasbihProgressDatabase database;

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) => database.insert(
    table,
    values,
    nullColumnHack: nullColumnHack,
    conflictAlgorithm: conflictAlgorithm,
  );

  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) => database.update(
    table,
    values,
    where: where,
    whereArgs: whereArgs,
    conflictAlgorithm: conflictAlgorithm,
  );
}
