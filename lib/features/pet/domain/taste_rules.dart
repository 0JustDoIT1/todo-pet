import 'dart:math';

import '../../todo/domain/categories.dart';
import 'foods.dart';
import 'pet_rules.dart';

/// 취향 규칙 (PRD 3.12). 수치는 초기값.
abstract final class TasteRules {
  /// 좋아하는 먹이를 먹으면 기분·애정도 효과에 곱하는 배율(내림).
  static const favoriteFoodMultiplier = 1.5;

  /// 좋아하는 배경이 장착돼 있을 때 시간당 기분 감소 (평소 [PetRules.moodPerHour]).
  static const favoriteBackgroundMoodPerHour = 1.0;

  /// 좋아하는 할일 카테고리 후보 (Phase 4, PRD 3.12): '기타'를 뺀 7개.
  static final favoriteCategoryIds = [
    for (final c in todoCategories)
      if (c.id != 'etc') c.id,
  ];

  /// 좋아하는 할일 카테고리를 무작위로 고른다.
  static String pickCategory(Random random) =>
      favoriteCategoryIds[random.nextInt(favoriteCategoryIds.length)];

  /// 좋아하는 먹이 등급을 무작위로 고른다.
  static String pickFood(Random random) =>
      foods[random.nextInt(foods.length)].id;

  /// [backgroundIds](기본 방 포함 전체 배경) 중 하나를 무작위로 고른다.
  static String pickBackground(Random random, List<String> backgroundIds) =>
      backgroundIds[random.nextInt(backgroundIds.length)];

  /// 먹이 효과. 좋아하는 먹이면 기분·애정도가 1.5배(내림), 배고픔 회복은 그대로.
  static ({int hunger, int mood, int affection}) foodEffect(
    FoodItem food, {
    required bool favorite,
  }) => (
    hunger: food.hunger,
    mood: favorite ? (food.mood * favoriteFoodMultiplier).floor() : food.mood,
    affection: favorite
        ? (food.affection * favoriteFoodMultiplier).floor()
        : food.affection,
  );

  /// 시간당 기분 감소. 좋아하는 배경이 장착돼 있으면 줄어든다.
  static double moodPerHour({
    required String? favoriteBackgroundId,
    required String equippedBackgroundId,
  }) => favoriteBackgroundId == equippedBackgroundId
      ? favoriteBackgroundMoodPerHour
      : PetRules.moodPerHour;
}
