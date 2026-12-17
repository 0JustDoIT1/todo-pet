import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
import '../../pet/ui/pet_providers.dart';
import '../../rewards/ui/reward_providers.dart';
import '../../todo/ui/todo_providers.dart';
import '../data/item_service.dart';

/// 보유한 배경·소품.
final ownedItemsProvider = FutureProvider<List<OwnedItem>>(
  (ref) => ref.watch(itemServiceProvider).owned(),
);

/// 장착한 배경 id.
final equippedBackgroundProvider = FutureProvider<String>(
  (ref) => ref.watch(itemServiceProvider).equippedBackground(),
);

/// 보유 프리즈 개수.
final freezeCountProvider = FutureProvider<int>(
  (ref) => ref.watch(itemServiceProvider).freezeCount(),
);

/// 아이템 동작을 실행하고 결과 문구나 오류 문구를 SnackBar로 보여준 뒤 관련 값을 새로 고친다.
Future<void> runItemAction(
  BuildContext context,
  WidgetRef ref,
  Future<String?> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  String? message;
  try {
    message = await action();
  } on AppException catch (e) {
    message = e.message;
  }
  ref.invalidate(ownedItemsProvider);
  ref.invalidate(equippedBackgroundProvider);
  ref.invalidate(freezeCountProvider);
  ref.invalidate(balanceProvider);
  ref.invalidate(footprintBalanceProvider);
  // 배경을 바꾸면 기분 감소·취향 발견이 바뀐다 (PRD 3.12).
  ref.invalidate(activePetProvider);
  ref.invalidate(ownedPetsProvider);
  if (message != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
