import 'package:equatable/equatable.dart';

class FavoriteCategory extends Equatable {
  final int id;
  final int itemId;

  const FavoriteCategory({
    required this.id,
    required this.itemId,
  });

  @override
  List<Object?> get props => [id, itemId];
}