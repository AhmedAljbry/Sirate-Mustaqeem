import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:dartz/dartz.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Read.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Recent_Reads.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Soar.dart';
import 'package:islamic/quran/domain/entities/Live/TV.dart';
import 'package:islamic/quran/domain/entities/Live/radios.dart';
import 'package:islamic/quran/domain/entities/Riwaya.dart';
import 'package:islamic/quran/domain/entities/Tadabor/Tadabor.dart';
import 'package:islamic/quran/domain/entities/Tafsir/tafsir.dart';
import 'package:islamic/quran/domain/entities/suwar/Suwar.dart';
abstract class BaseQuranRepositories
{
  Future<Either<Failure,List<Ayah>>>getAyah({
    required int surahId,
    required int readerId,
  });
  Future<Either<Failure,List<Read>>> getRead();
  Future<Either<Failure,List<RecentReads>>> getRecentReads();
  Future<Either<Failure,List<Soar>>>getSoar({required int readerId,});
  Future<Either<Failure,List<Radios>>> getRadios();
  Future<Either<Failure,List<Tv>>> getTv();
  Future<Either<Failure,List<Suwar>>> getSurah();
  Future<Either<Failure,List<Tadabor>>> getTadabor({  required int suraId,});
  Future<Either<Failure,List<TafsirItem>>> getTafsirItem({
    required int suraId,
    required int tafsirId
  });
  Future<Either<Failure,List<Riwaya>>> getRiwaya();
}