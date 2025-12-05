import 'package:equatable/equatable.dart';

class AzkarPrayerCategory extends Equatable {
  final String category;
  final String search;

  const AzkarPrayerCategory({
    required this.category,
    required this.search,
  });

  @override
  List<Object?> get props => [category, search];
}
