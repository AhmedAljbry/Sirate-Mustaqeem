import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerCategory.dart';

class AzkarPrayerCategoryModel extends AzkarPrayerCategory {
  AzkarPrayerCategoryModel({
    required super.category,
    required super.search,
  });

  factory AzkarPrayerCategoryModel.fromJson(Map<String, dynamic> json) {
    return AzkarPrayerCategoryModel(
      category: json['category'],
      search: json['search'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'search': search,
    };
  }

  AzkarPrayerCategory toEntity() {
    return AzkarPrayerCategory(
      category: category,
      search: search,
    );
  }
}
