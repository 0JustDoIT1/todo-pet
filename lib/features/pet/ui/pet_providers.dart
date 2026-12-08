import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/ui/day_change_watcher.dart';
import '../data/pet_service.dart';

/// 활성 펫의 현재 상태 (없으면 null).
/// 앱을 다시 열 때(날짜 넘김 재처리) 함께 새로 계산되도록 dayRolloverProvider를 본다.
final activePetProvider = FutureProvider<PetView?>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(petServiceProvider).activePet();
});

/// 보유한 펫 목록 (입양 가능 종, 설정의 펫 교체).
final ownedPetsProvider = FutureProvider<List<Pet>>(
  (ref) => ref.watch(petServiceProvider).allPets(),
);

/// 가진 먹이 개수 (등급 id → 개수, PRD 3.5). 사거나 주면 invalidate한다.
final foodStockProvider = FutureProvider<Map<String, int>>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(petServiceProvider).foodStock();
});

/// 상점에서 열 탭 (0 먹이 · 1 배경 · 2 소품 · 3 프리즈 · 4 펫). 다른 화면에서 상점의 특정 탭으로
/// 보낼 때 정하고, 상점이 그 탭으로 옮긴 뒤 null로 되돌린다.
class ShopTabRequest extends Notifier<int?> {
  @override
  int? build() => null;

  void open(int tab) => state = tab;
  void done() => state = null;
}

final shopTabRequestProvider = NotifierProvider<ShopTabRequest, int?>(
  ShopTabRequest.new,
);
