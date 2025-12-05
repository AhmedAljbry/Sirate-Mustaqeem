
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Tafsir/tafsir.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetTafsirItemUsecase extends BaseUseCase<List<TafsirItem>,TafsirParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetTafsirItemUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<TafsirItem>>> call(TafsirParameters parameters)async {
    return await baseQuranRepositories.getTafsirItem(suraId:parameters.suraId ,tafsirId:parameters.suraId );
  }
  

}
class TafsirParameters  extends Equatable
{
  final int suraId;
  final int tafsirId;


  const TafsirParameters({required this.suraId,required this.tafsirId});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        this.suraId,
        this.tafsirId
      ];}