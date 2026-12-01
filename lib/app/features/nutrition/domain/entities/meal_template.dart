import 'package:equatable/equatable.dart';

import 'meal.dart';

final class MealTemplate extends Equatable {
  const MealTemplate({
    required this.id, required this.details, required this.favorite,
    required this.createdAt, required this.updatedAt,
  });

  final int id;
  final MealDetails details;
  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object> get props => [id, details, favorite, createdAt, updatedAt];
}
