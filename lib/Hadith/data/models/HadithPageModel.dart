import 'package:islamic/Hadith/domain/entities/HadithPage.dart';
import 'package:islamic/Hadith/domain/entities/Hadith.dart';
import 'package:islamic/Hadith/data/models/HadithModel.dart';

class HadithPageModel extends HadithPage {
  const HadithPageModel({
    required super.currentPage,
    required super.data,
    required super.lastPage,
    required super.nextPageUrl,
    required super.prevPageUrl,
    required super.total,
  });

  factory HadithPageModel.fromJson(Map<String, dynamic> json) {
    return HadithPageModel(
      currentPage: json['current_page'] ?? 1,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => HadithModel.fromJson(e).toEntity())
          .toList(),
      lastPage: json['last_page'] ?? 1,
      nextPageUrl: json['next_page_url'],
      prevPageUrl: json['prev_page_url'],
      total: json['total'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'data': data.map((e) => HadithModel.fromEntity(e).toJson()).toList(),
      'last_page': lastPage,
      'next_page_url': nextPageUrl,
      'prev_page_url': prevPageUrl,
      'total': total,
    };
  }

  factory HadithPageModel.fromEntity(HadithPage entity) {
    return HadithPageModel(
      currentPage: entity.currentPage,
      data: entity.data,
      lastPage: entity.lastPage,
      nextPageUrl: entity.nextPageUrl,
      prevPageUrl: entity.prevPageUrl,
      total: entity.total,
    );
  }

  HadithPage toEntity() {
    return HadithPage(
      currentPage: currentPage,
      data: data,
      lastPage: lastPage,
      nextPageUrl: nextPageUrl,
      prevPageUrl: prevPageUrl,
      total: total,
    );
  }
}
