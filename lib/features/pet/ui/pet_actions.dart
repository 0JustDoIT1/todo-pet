import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/text/josa.dart';
import '../../todo/ui/todo_providers.dart';
import '../data/pet_service.dart';
import '../domain/foods.dart';
import 'pet_providers.dart';

/// 가진 먹이 하나를 활성 펫에게 준다 (홈 돌보기, PRD 3.5). 먹은 모습은 홈의 펫이 보여 주고,
/// SnackBar는 자랐을 때·좋아하는 먹이를 처음 알았을 때·못 줬을 때만 띄운다.
/// 성공하면 결과를, 실패하면 null을 돌려준다.
Future<FeedResult?> feedPet(
  BuildContext context,
  WidgetRef ref,
  FoodItem food,
) async {
  final messenger = ScaffoldMessenger.of(context);
  FeedResult? result;
  String? message;
  try {
    result = await ref.read(petServiceProvider).feed(food.id);
    // 먹기 전 단계의 메뉴 이름으로 알린다(자라면 다음부터 새 메뉴).
    final name = food.nameFor(
      result.grewUp ? result.view.pet.stage - 1 : result.view.pet.stage,
    );
    // 처음 좋아하는 먹이를 알게 되면 알려준다 (PRD 3.12).
    final notes = [
      if (result.grewUp) '쑥 자랐어요!',
      if (result.discoveredFavorite)
        '${Josa.topic(result.view.pet.name)} ${Josa.object(name)} 정말 좋아해요!',
    ];
    if (notes.isNotEmpty) message = notes.join(' · ');
  } on AppException catch (e) {
    message = e.message;
  }
  ref.invalidate(activePetProvider);
  ref.invalidate(ownedPetsProvider);
  ref.invalidate(foodStockProvider);
  if (message != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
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
