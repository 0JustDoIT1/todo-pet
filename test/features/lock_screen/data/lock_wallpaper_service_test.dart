import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/lock_screen/data/lock_wallpaper_service.dart';
import 'package:todo_pet/features/lock_screen/data/wallpaper_bridge.dart';
import 'package:todo_pet/features/onboarding/data/onboarding_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';

import '../../../helpers/no_taste.dart';

/// 휴대폰 대신 적용한 그림 값을 기록한다.
class FakeWallpaper implements WallpaperBridge {
  String? key;
  final applied = <String>[];
  bool isSupported = true;
  bool allowed = true;
  var cleared = 0;

  @override
  bool get supported => isSupported;

  @override
  Future<String?> lastKey() async => key;

  @override
  Future<bool> setLockWallpaper(Uint8List png, String key) async {
    if (!allowed) return false;
    applied.add(key);
    this.key = key;
    return true;
  }

  @override
  Future<void> clearKey() async {
    cleared++;
    key = null;
  }
}

void main() {
  late AppDatabase db;
  late FakeWallpaper bridge;
  late PetService pets;
  late LockWallpaperService service;
  final rendered = <LockWallpaperArt>[];
  DateTime now() => DateTime(2026, 12, 13, 15);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    bridge = FakeWallpaper();
    pets = PetService(db, PointService(db, now), now, noTaste);
    rendered.clear();
    service = LockWallpaperService(db, pets, bridge, (art, w, h) async {
      rendered.add(art);
      return Uint8List(0);
    });
  });
  tearDown(() => db.close());

  Future<bool> enabled() async =>
      (await db.select(db.userProfile).getSingle()).lockWallpaper;

  Future<void> equip(String backgroundId) => db
      .update(db.userProfile)
      .write(UserProfileCompanion(equippedBackgroundId: Value(backgroundId)));

  test('꺼져 있으면 아무것도 바꾸지 않는다 (기본은 꺼짐)', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    expect(await enabled(), isFalse);
    expect(await service.sync(1080, 2280), LockWallpaperResult.skipped);
    expect(bridge.applied, isEmpty);
  });

  test('켜면 바로 적용하고, 그림이 그대로면 다시 적용하지 않는다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    expect(await service.enable(1080, 2280), LockWallpaperResult.applied);
    expect(await enabled(), isTrue);
    expect(rendered.single, (
      backgroundId: 'bg_default',
      speciesId: 'cat',
      stage: 1,
      skinId: null,
      accessoryId: null,
    ));
    expect(await service.sync(1080, 2280), LockWallpaperResult.unchanged);
    expect(bridge.applied, hasLength(1));
  });

  test('켜 둔 채로 방 배경·색상이 바뀌면 다시 만든다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await service.enable(1080, 2280);
    await equip('bg_mint');
    expect(await service.sync(1080, 2280), LockWallpaperResult.applied);
    expect(rendered.last.backgroundId, 'bg_mint');
    await db
        .update(db.pets)
        .write(const PetsCompanion(skinId: Value('cat_black')));
    expect(await service.sync(1080, 2280), LockWallpaperResult.applied);
    expect(rendered.last.skinId, 'cat_black');
    expect(bridge.applied, hasLength(3));
  });

  test('끄면 더 바꾸지 않고, 다시 켜면 처음부터 적용한다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await service.enable(1080, 2280);
    await service.disable();
    expect(await enabled(), isFalse);
    expect(bridge.cleared, 1);
    await equip('bg_mint');
    expect(await service.sync(1080, 2280), LockWallpaperResult.skipped);
    expect(await service.enable(1080, 2280), LockWallpaperResult.applied);
    expect(bridge.applied, hasLength(2));
  });

  test('휴대폰이 막아 두면 켜지 않은 채로 둔다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    bridge.allowed = false;
    expect(await service.enable(1080, 2280), LockWallpaperResult.failed);
    expect(await enabled(), isFalse);
  });

  test('잠금화면을 바꿀 수 없는 플랫폼(iOS)에서는 켜지 않는다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    bridge.isSupported = false;
    expect(await service.enable(1080, 2280), LockWallpaperResult.unsupported);
    expect(await enabled(), isFalse);
  });

  test('함께하는 펫이 없으면 적용하지 않는다', () async {
    expect(await service.enable(1080, 2280), LockWallpaperResult.skipped);
    expect(await enabled(), isFalse);
    expect(bridge.applied, isEmpty);
  });
}
