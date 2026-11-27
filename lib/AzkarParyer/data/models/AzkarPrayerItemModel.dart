import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerItem.dart';

class AzkarPrayerItemModel extends AzkarPrayerItem {
  const AzkarPrayerItemModel({
    required super.category,
    required super.zekr,
    required super.description,
    required super.count,
    required super.reference,
    required super.search,
  });

  factory AzkarPrayerItemModel.fromJson(Map<String, dynamic> json) {
    return AzkarPrayerItemModel(
      category: json['category'],
      zekr: json['zekr'],
      description: json['description'],
      count: json['count'],
      reference: json['reference'],
      search: json['search'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'zekr': zekr,
      'description': description,
      'count': count,
      'reference': reference,
      'search': search,
    };
  }

  AzkarPrayerItem toEntity() {
    return AzkarPrayerItem(
      category: category,
      zekr: zekr,
      description: description,
      count: count,
      reference: reference,
      search: search,
    );
  }
}
