import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/text/josa.dart';
import '../../todo/ui/todo_providers.dart';
import '../data/pet_service.dart';
import '../domain/foods.dart';
import 'pet_providers.dart';

/// 먹이를 사서 활성 펫에게 주고 결과를 SnackBar로 알린다 (홈·상점 공용).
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
    message = result.grewUp
        ? '$name -${food.price}P · 쑥 자랐어요!'
        : '$name -${food.price}P';
    // 처음 좋아하는 먹이를 알게 되면 알려준다 (PRD 3.12).
    if (result.discoveredFavorite) {
      message += ' · ${Josa.topic(result.view.pet.name)} 이걸 정말 좋아해요!';
    }
  } on AppException catch (e) {
    message = e.message;
  }
  ref.invalidate(activePetProvider);
  ref.invalidate(ownedPetsProvider);
  ref.invalidate(balanceProvider);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  return result;
}
