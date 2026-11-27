import 'package:equatable/equatable.dart';
import 'package:islamic/Hadith/domain/entities/Hadith.dart';

class HadithPage extends Equatable {
  final int currentPage;
  final List<Hadith> data;
  final int lastPage;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final int total;

  const HadithPage({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.nextPageUrl,
    required this.prevPageUrl,
    required this.total,
  });

  @override
  List<Object?> get props => [
    currentPage,
    data,
    lastPage,
    nextPageUrl,
    prevPageUrl,
    total,
  ];
}
