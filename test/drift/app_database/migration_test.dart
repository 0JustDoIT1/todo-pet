// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v4.dart' as v4;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // v1 사용자 데이터(펫·프로필·할일·포인트)가 v4까지 올라가도 그대로 남고,
  // 새 컬럼은 비어 있는지 확인한다.
  test('v1 → v4: 기존 데이터를 유지하고 새 컬럼은 비어 있다', () async {
    const created = 1764000000;
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 4,
      createOld: v1.DatabaseAtV1.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.pets,
          const v1.PetsData(
            id: 1,
            speciesId: 'dog',
            name: 'BoriDog',
            stage: 1,
            exp: 24,
            mood: 40,
            hunger: 30,
            lastUpdatedAt: created,
            tapCount: 3,
            tapDate: '2026-11-30',
          ),
        );
        batch.insert(
          oldDb.userProfile,
          const v1.UserProfileData(
            id: 1,
            activePetId: 1,
            lastProcessedDate: '2026-11-29',
            onboardingDone: 1,
          ),
        );
        batch.insert(
          oldDb.pointHistory,
          const v1.PointHistoryData(
            id: 1,
            amount: 10,
            reason: 'completion',
            date: '2026-11-30',
            createdAt: created,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), [
          const v4.PetsData(
            id: 1,
            speciesId: 'dog',
            name: 'BoriDog',
            stage: 1,
            exp: 24,
            mood: 40,
            hunger: 30,
            lastUpdatedAt: created,
            tapCount: 3,
            tapDate: '2026-11-30',
            lastTapGainAt: null,
          ),
        ]);
        expect(await newDb.select(newDb.userProfile).get(), [
          const v4.UserProfileData(
            id: 1,
            activePetId: 1,
            lastProcessedDate: '2026-11-29',
            onboardingDone: 1,
            equippedBackgroundId: null,
          ),
        ]);
        expect(
          (await newDb.select(newDb.pointHistory).get()).single.amount,
          10,
        );
        expect(await newDb.select(newDb.ownedItems).get(), isEmpty);
        expect(await newDb.select(newDb.streakFreezes).get(), isEmpty);
      },
    );
  });
}
