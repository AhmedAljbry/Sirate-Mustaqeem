import 'package:equatable/equatable.dart';

class AzkarPrayerItem extends Equatable {
  final int category;
  final String zekr;
  final String description;
  final int count;
  final String reference;
  final String search;

  const AzkarPrayerItem({
    required this.category,
    required this.zekr,
    required this.description,
    required this.count,
    required this.reference,
    required this.search,
  });

  @override
  List<Object?> get props => [category, zekr, description, count, reference, search];
}
