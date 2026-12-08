import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/text/josa.dart';
import '../../todo/ui/todo_providers.dart';
import '../data/pet_service.dart';
import '../domain/foods.dart';
import 'pet_providers.dart';

/// 가진 먹이 하나를 활성 펫에게 주고 결과를 SnackBar로 알린다 (홈 돌보기, PRD 3.5).
/// 성공하면 결과를, 실패하면 null을 돌려준다.
Future<FeedResult?> feedPet(
  BuildContext context,
  WidgetRef ref,
  FoodItem food,
) async {
  final messenger = ScaffoldMessenger.of(context);
  FeedResult? result;
  String message;
  try {
    result = await ref.read(petServiceProvider).feed(food.id);
    // 먹기 전 단계의 메뉴 이름으로 알린다(자라면 다음부터 새 메뉴).
    final name = food.nameFor(
      result.grewUp ? result.view.pet.stage - 1 : result.view.pet.stage,
    );
    message = result.grewUp ? '$name 냠냠 · 쑥 자랐어요!' : '$name 냠냠';
    // 처음 좋아하는 먹이를 알게 되면 알려준다 (PRD 3.12).
    if (result.discoveredFavorite) {
      message += ' · ${Josa.topic(result.view.pet.name)} 이걸 정말 좋아해요!';
    }
  } on AppException catch (e) {
    message = e.message;
  }
  ref.invalidate(activePetProvider);
  ref.invalidate(ownedPetsProvider);
  ref.invalidate(foodStockProvider);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  return result;
}

/// 먹이를 하나 사서 보관한다 (상점 먹이 탭, PRD 3.5). 메뉴 이름은 [stage] 단계 것.
Future<void> buyFood(
  BuildContext context,
  WidgetRef ref,
  FoodItem food, {
  required int stage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  String message;
  try {
    final count = await ref.read(petServiceProvider).buyFood(food.id);
    message = '${food.nameFor(stage)} -${food.price}P · 가진 개수 $count';
  } on AppException catch (e) {
    message = e.message;
  }
  ref.invalidate(foodStockProvider);
  ref.invalidate(balanceProvider);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
