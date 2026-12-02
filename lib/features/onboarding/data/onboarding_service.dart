import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../pet/data/pet_service.dart';

/// 온보딩 (PRD F6). 고른 펫을 저장하고 완료로 표시한다(한 트랜잭션).
/// 펫을 저장하기 전에 앱을 끄면 아무것도 저장되지 않아 다시 열 때 처음부터 한다.
/// 첫 할일은 온보딩에서 받지 않고 홈에서 안내한다.
class OnboardingService {
  OnboardingService(this._db, this._pets);

  final AppDatabase _db;
  final PetService _pets;

  Future<bool> isDone() async =>
      (await _db.select(_db.userProfile).getSingle()).onboardingDone;

  Future<void> finish({required String speciesId, required String petName}) =>
      _db.transaction(() async {
        await _pets.create(speciesId: speciesId, name: petName);
        await _db
            .update(_db.userProfile)
            .write(const UserProfileCompanion(onboardingDone: Value(true)));
      });
}

final onboardingServiceProvider = Provider<OnboardingService>(
  (ref) => OnboardingService(
    ref.watch(appDatabaseProvider),
    ref.watch(petServiceProvider),
  ),
);

final onboardingDoneProvider = FutureProvider<bool>(
  (ref) => ref.watch(onboardingServiceProvider).isDone(),
);
