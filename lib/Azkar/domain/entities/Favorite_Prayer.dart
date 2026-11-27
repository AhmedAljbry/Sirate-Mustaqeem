import 'package:equatable/equatable.dart';

class FavoritePrayer extends Equatable {
  final int id;
  final int itemId;

  const FavoritePrayer({
    required this.id,
    required this.itemId,
  });

  @override
  List<Object?> get props => [id, itemId];
}
