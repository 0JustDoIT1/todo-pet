import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import '../../pet/data/pet_service.dart';
import '../../pet/domain/pet_skins.dart';
import '../../points/data/point_service.dart';
import '../../points/domain/point_reason.dart';
import '../../rewards/domain/footprint_reason.dart';
import '../../../core/date/date_key.dart';
import '../../pet/domain/prop_play_rules.dart';
import '../domain/pet_flair.dart';
import '../domain/pet_wear.dart';
import '../domain/shop_items.dart';

/// 배경·소품 구매와 장착·배치 (PRD 3.8).
/// 구매는 포인트 지출과 보유 기록을 한 트랜잭션으로 묶는다.
class ItemService {
  ItemService(this._db, this._points, this._pets, this._now);

  final AppDatabase _db;
  final PointService _points;
  final PetService _pets;
  final DateTime Function() _now;

  /// 보유한 배경·소품·색상.
  Future<List<OwnedItem>> owned() => _db.select(_db.ownedItems).get();

  /// 장착한 배경 id. 장착하지 않았으면 기본 방.
  Future<String> equippedBackground() async =>
      (await _db.select(_db.userProfile).getSingle()).equippedBackgroundId ??
      defaultBackgroundId;

  /// 배경·소품 구매. 같은 아이템은 한 번만 산다.
  Future<void> buy(String itemId) => _db.transaction(() async {
    final item = shopItemById(itemId);
    // 교환소 한정 소품은 포인트로 못 산다 (PRD 3.25)
    if (item == null || item.footprints != null) throw const ItemNotFound();
    if (await _find(itemId) != null) throw const ItemAlreadyOwned();
    // 계절·기념일 소품도 늘 판다 (PRD 3.28, 2026-12-23 한정에서 일반 테마로)
    await _points.spend(
      price: item.price,
      reason: PointReason.item,
      itemId: item.id,
    );
    await _db
        .into(_db.ownedItems)
        .insert(
          OwnedItemsCompanion.insert(
            itemId: item.id,
            kind: item.kind,
            acquiredAt: _now(),
          ),
        );
  });

  /// 펫 색상 구매 (PRD 3.8). 함께하고 있는(보유한) 펫 계열의 색상만, 한 번만 산다.
  Future<void> buySkin(String skinId) => _db.transaction(() async {
    final skin = skinById(skinId);
    if (skin == null) throw const ItemNotFound();
    final pet = await (_db.select(
      _db.pets,
    )..where((p) => p.speciesId.equals(skin.speciesId))).getSingleOrNull();
    if (pet == null) throw const PetNotFound();
    if (await _find(skinId) != null) throw const ItemAlreadyOwned();
    await _points.spend(
      price: PetSkinRules.price,
      reason: PointReason.item,
      itemId: skin.id,
    );
    await _db
        .into(_db.ownedItems)
        .insert(
          OwnedItemsCompanion.insert(
            itemId: skin.id,
            kind: ItemKind.skin,
            acquiredAt: _now(),
          ),
        );
  });

  /// 펫 꾸밈(걸음 자국·주변 반짝임)을 포인트로 산다 (PRD 3.27). 교환소 것은 포인트로 살 수 없다.
  Future<void> buyFlair(String flairId) => _db.transaction(() async {
    final flair = flairById(flairId);
    final price = flair?.price;
    if (flair == null || price == null) throw const ItemNotFound();
    if (await _find(flair.id) != null) throw const ItemAlreadyOwned();
    await _points.spend(
      price: price,
      reason: PointReason.item,
      itemId: flair.id,
    );
    await _addOwned(flair.id, kindOf(flair.slot));
  });

  /// 교환소 (PRD 3.25): 발자국으로 카드 테두리·펫 꾸밈·소품을 받는다. 같은 것은 한 번만
  /// (발자국 이력 키 `exchange:<id>`).
  Future<void> exchange(String itemId) => _db.transaction(() async {
    final cost = exchangeCost(itemId);
    if (cost == null) throw const ItemNotFound();
    if (await _find(itemId) != null) throw const ItemAlreadyOwned();
    final sum = _db.footprintHistory.amount.sum();
    final balance =
        (await (_db.selectOnly(
          _db.footprintHistory,
        )..addColumns([sum])).getSingle()).read(sum) ??
        0;
    if (balance < cost) throw const InsufficientFootprints();
    await _db
        .into(_db.footprintHistory)
        .insert(
          FootprintHistoryCompanion.insert(
            amount: -cost,
            reason: FootprintReason.exchange,
            refKey: 'exchange:$itemId',
            date: dateKey(_now()),
            createdAt: _now(),
          ),
        );
    final flair = flairById(itemId);
    await _addOwned(
      itemId,
      cardFrameById(itemId) != null
          ? ItemKind.frame
          : flair != null
          ? kindOf(flair.slot)
          : ItemKind.prop,
    );
  });

  /// 펫 꾸밈을 [slot] 자리에 고른다. null이면 없앤다(풍선은 기본). 산 것은 모든 펫이 같이 쓰고
  /// 펫마다 따로 고른다 (PRD 3.27).
  Future<void> setFlair(int petId, FlairSlot slot, String? flairId) async {
    if (flairId != null) {
      final flair = flairById(flairId);
      final owned = await _find(flairId);
      if (flair == null || flair.slot != slot || owned == null) {
        throw const ItemNotOwned();
      }
    }
    await (_db.update(_db.pets)..where((p) => p.id.equals(petId))).write(
      switch (slot) {
        FlairSlot.trail => PetsCompanion(trailId: Value(flairId)),
        FlairSlot.aura => PetsCompanion(auraId: Value(flairId)),
        FlairSlot.bubble => PetsCompanion(bubbleId: Value(flairId)),
      },
    );
  }

  /// 전용 자리 (PRD 3.27): 가진 쉬기 소품 하나를 펫 자리로 고른다. null이면 없앤다.
  Future<void> setBed(int petId, String? propId) async {
    if (propId != null) {
      final owned = await _find(propId);
      if (owned == null ||
          owned.kind != ItemKind.prop ||
          !PetBedRules.canBeBed(propId)) {
        throw const ItemNotOwned();
      }
    }
    await (_db.update(_db.pets)..where((p) => p.id.equals(petId))).write(
      PetsCompanion(bedPropId: Value(propId)),
    );
  }

  /// 뺀 액세서리 돌려주기 (2026-12-23): 산 액세서리를 포인트로 샀으면 포인트, 교환소에서
  /// 바꿨으면 발자국으로 한 번 돌려주고 보유·입힘을 지운다. 지우고 나면 다시 하지 않는다.
  /// 돌려준 수 (포인트, 발자국).
  Future<({int points, int footprints})> refundAccessories() =>
      _db.transaction(() async {
        final owned = await (_db.select(
          _db.ownedItems,
        )..where((i) => i.kind.equalsValue(ItemKind.accessory))).get();
        var points = 0;
        var footprints = 0;
        final today = dateKey(_now());
        for (final item in owned) {
          final cost = retiredAccessories[item.itemId];
          final exchanged =
              await (_db.select(_db.footprintHistory)
                    ..where((f) => f.refKey.equals('exchange:${item.itemId}')))
                  .getSingleOrNull();
          if (exchanged != null) {
            footprints += -exchanged.amount;
            await _db
                .into(_db.footprintHistory)
                .insert(
                  FootprintHistoryCompanion.insert(
                    amount: -exchanged.amount,
                    reason: FootprintReason.refund,
                    refKey: 'refund:${item.itemId}',
                    date: today,
                    createdAt: _now(),
                  ),
                );
          } else if (cost?.price case final price?) {
            points += price;
            await _db
                .into(_db.pointHistory)
                .insert(
                  PointHistoryCompanion.insert(
                    amount: price,
                    reason: PointReason.refund,
                    date: today,
                    createdAt: _now(),
                    itemId: Value('refund:${item.itemId}'),
                  ),
                );
          }
        }
        await (_db.delete(
          _db.ownedItems,
        )..where((i) => i.kind.equalsValue(ItemKind.accessory))).go();
        await _db
            .update(_db.pets)
            .write(const PetsCompanion(accessoryId: Value(null)));
        return (points: points, footprints: footprints);
      });

  /// 펫 카드 테두리를 고른다. null이면 기본 (PRD 3.25).
  Future<void> setCardFrame(int petId, String? frameId) async {
    if (frameId != null) {
      final owned = await _find(frameId);
      if (owned == null || owned.kind != ItemKind.frame) {
        throw const ItemNotOwned();
      }
    }
    await (_db.update(_db.pets)..where((p) => p.id.equals(petId))).write(
      PetsCompanion(cardFrameId: Value(frameId)),
    );
  }

  Future<void> _addOwned(String id, ItemKind kind) => _db
      .into(_db.ownedItems)
      .insert(
        OwnedItemsCompanion.insert(itemId: id, kind: kind, acquiredAt: _now()),
      );

  /// 배경 장착. [itemId]가 null이거나 기본 방이면 기본 방으로 되돌린다.
  /// 활성 펫이 이 방을 좋아하는 걸 이번에 알게 됐으면 펫 이름을 돌려준다 (PRD 3.12).
  Future<String?> equipBackground(String? itemId) => _db.transaction(() async {
    if (itemId != null && itemId != defaultBackgroundId) {
      final owned = await _find(itemId);
      if (owned == null || owned.kind != ItemKind.background) {
        throw const ItemNotOwned();
      }
    }
    // 바꾸기 전까지의 기분 감소를 지금 배경 기준으로 확정한다.
    await _pets.checkpointActive();
    await _db
        .update(_db.userProfile)
        .write(
          UserProfileCompanion(
            equippedBackgroundId: Value(
              itemId == defaultBackgroundId ? null : itemId,
            ),
          ),
        );
    return _pets.discoverFavoriteBackground();
  });

  /// 소품을 맵 위 ([x], [y]) 비율 위치에 놓거나 옮긴다.
  Future<void> placeProp(String itemId, double x, double y) async {
    final owned = await _find(itemId);
    if (owned == null || owned.kind != ItemKind.prop) {
      throw const ItemNotOwned();
    }
    await (_db.update(
      _db.ownedItems,
    )..where((i) => i.itemId.equals(itemId))).write(
      OwnedItemsCompanion(
        placedX: Value(x.clamp(0, 1).toDouble()),
        placedY: Value(y.clamp(0, 1).toDouble()),
      ),
    );
  }

  /// 소품을 맵에서 치운다(보유는 그대로).
  Future<void> removeProp(String itemId) async {
    if (await _find(itemId) == null) throw const ItemNotOwned();
    await (_db.update(
      _db.ownedItems,
    )..where((i) => i.itemId.equals(itemId))).write(
      const OwnedItemsCompanion(placedX: Value(null), placedY: Value(null)),
    );
  }

  Future<OwnedItem?> _find(String itemId) => (_db.select(
    _db.ownedItems,
  )..where((i) => i.itemId.equals(itemId))).getSingleOrNull();
}

final itemServiceProvider = Provider<ItemService>(
  (ref) => ItemService(
    ref.watch(appDatabaseProvider),
    ref.watch(pointServiceProvider),
    ref.watch(petServiceProvider),
    ref.watch(nowProvider),
  ),
);
