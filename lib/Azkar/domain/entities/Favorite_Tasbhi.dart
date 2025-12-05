import 'package:equatable/equatable.dart';

class FavoriteTasbhi extends Equatable {
  final int id;
  final int itemId;

  const FavoriteTasbhi({
    required this.id,
    required this.itemId,
  });

  @override
  List<Object?> get props => [id, itemId];
}
