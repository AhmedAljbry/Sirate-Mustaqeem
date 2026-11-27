import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';

import '../error/exceptions.dart';
import '../util/bloc/dua/dua_bloc.dart';
import '../util/bloc/juz/juz_bloc.dart';
import '../util/bloc/quran/quran_bloc.dart';
import '../util/bloc/surah/surah_bloc.dart';
import '../util/bloc/tasbih/tasbih_bloc.dart';
import 'database_service.dart';

class DatabaseTable {
  static Future<void> cachedDataFromDb(
    Database db,
    BuildContext context,
  ) async {
    try {
      final results = await Future.wait([
        db.query('dua'),
        DatabaseService().getFavoriteAyatIdsByLatest(db),
        db.query('tasbih'),
        db.query('juz'),
      ]);

      final duas = results[0] as List<Map<String, Object?>>;
      final favoriteAyatIds = results[1] as List<int>;
      final tasbihs = results[2] as List<Map<String, Object?>>;
      final juzs = results[3] as List<Map<String, Object?>>;

      BlocProvider.of<DuaBloc>(context).add(FetchDua(duas));
      BlocProvider.of<QuranBloc>(
        context,
      ).add(FetchQuran(favoriteAyatIds: favoriteAyatIds));
      BlocProvider.of<SurahBloc>(context).add(FetchSurah());
      BlocProvider.of<TasbihBloc>(context).add(FetchTasbih(tasbihs));
      BlocProvider.of<JuzBloc>(context).add(FetchJuz(juzs));
    } catch (e) {
      throw LocalException(e.toString());
    }
  }
}
