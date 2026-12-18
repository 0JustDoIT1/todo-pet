import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/db/app_database.dart';
import '../../pet/data/pet_service.dart';
import '../../shop/domain/shop_items.dart';
import '../domain/lock_wallpaper_rules.dart';
import 'wallpaper_bridge.dart';

/// 잠금화면 그림 재료: 장착한 방 배경과 함께하는 펫.
typedef LockWallpaperArt = ({
  String backgroundId,
  String speciesId,
  int stage,
  String? skinId,
  String? accessoryId,
});

/// [art]로 [width]×[height] 잠금화면 PNG를 만든다 (ui/lock_wallpaper_painter.dart).
typedef LockWallpaperRenderer =
    Future<Uint8List> Function(LockWallpaperArt art, int width, int height);

/// 한 번 맞춰 본 결과.
enum LockWallpaperResult {
  /// 새 그림으로 바꿨다.
  applied,

  /// 켜져 있지만 그림이 그대로라 하지 않았다.
  unchanged,

  /// 꺼져 있거나 함께하는 펫이 없다.
  skipped,

  /// 이 휴대폰에서는 할 수 없다(iOS 등).
  unsupported,

  /// 휴대폰이 막았거나 그리다 실패했다.
  failed,
}

/// 잠금화면 꾸미기 (PRD 3.19). 켜 두면 방 배경·함께하는 펫·단계·색상이 바뀔 때 잠금화면을 다시 만든다.
class LockWallpaperService {
  LockWallpaperService(this._db, this._pets, this._bridge, this._render);

  final AppDatabase _db;
  final PetService _pets;
  final WallpaperBridge _bridge;
  final LockWallpaperRenderer _render;

  bool get supported => _bridge.supported;

  Stream<bool> watchEnabled() =>
      _db.select(_db.userProfile).watchSingle().map((p) => p.lockWallpaper);

  Future<bool> _enabled() async =>
      (await _db.select(_db.userProfile).getSingle()).lockWallpaper;

  Future<void> _setEnabled(bool on) => _db
      .update(_db.userProfile)
      .write(UserProfileCompanion(lockWallpaper: Value(on)));

  /// 지금 그릴 재료. 함께하는 펫이 없으면 null.
  Future<LockWallpaperArt?> art() async {
    final pet = await _pets.activePet();
    if (pet == null) return null;
    final profile = await _db.select(_db.userProfile).getSingle();
    return (
      backgroundId: profile.equippedBackgroundId ?? defaultBackgroundId,
      speciesId: pet.pet.speciesId,
      stage: pet.pet.stage,
      skinId: pet.pet.skinId,
      accessoryId: pet.pet.accessoryId,
    );
  }

  /// 켜져 있으면 지금 재료로 잠금화면을 맞춘다. [force]면 그림이 같아도 다시 적용한다.
  Future<LockWallpaperResult> sync(
    int width,
    int height, {
    bool force = false,
  }) async {
    if (!_bridge.supported) return LockWallpaperResult.unsupported;
    try {
      final art = await this.art();
      if (art == null || !await _enabled()) return LockWallpaperResult.skipped;
      final key = LockWallpaperRules.key(
        backgroundId: art.backgroundId,
        speciesId: art.speciesId,
        stage: art.stage,
        skinId: art.skinId,
        accessoryId: art.accessoryId,
        width: width,
        height: height,
      );
      final last = force ? null : await _bridge.lastKey();
      if (!LockWallpaperRules.needsApply(
        enabled: true,
        lastKey: last,
        key: key,
        force: force,
      )) {
        return LockWallpaperResult.unchanged;
      }
      final png = await _render(art, width, height);
      return await _bridge.setLockWallpaper(png, key)
          ? LockWallpaperResult.applied
          : LockWallpaperResult.failed;
    } catch (e) {
      debugPrint('잠금화면 꾸미기 실패: ${e.runtimeType}');
      return LockWallpaperResult.failed;
    }
  }

  /// 켜고 바로 적용한다. 적용하지 못하면 다시 끈다.
  Future<LockWallpaperResult> enable(int width, int height) async {
    if (!_bridge.supported) return LockWallpaperResult.unsupported;
    await _setEnabled(true);
    final result = await sync(width, height, force: true);
    if (result != LockWallpaperResult.applied) await _setEnabled(false);
    return result;
  }

  /// 끈다. 잠금화면은 그대로 두고 더 바꾸지 않는다(원래 배경은 저장해 두지 않았다).
  Future<void> disable() async {
    await _setEnabled(false);
    if (!_bridge.supported) return;
    try {
      await _bridge.clearKey();
    } catch (e) {
      debugPrint('잠금화면 꾸미기 끄기 실패: ${e.runtimeType}');
    }
  }
}
