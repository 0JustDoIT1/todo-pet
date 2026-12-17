import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../shop/domain/shop_items.dart';
import '../domain/behavior_rules.dart';
import '../domain/dex_rules.dart';
import '../domain/pet_rules.dart';
import '../domain/pet_skins.dart';
import '../domain/species.dart';

/// 도감 (PRD 3.26). 본 모션만 따로 남기고, 나머지 칸은 펫·보유 아이템 기록으로 채운다.
class DexService {
  DexService(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  /// [speciesId] 펫이 [move]를 하는 것을 봤다. 그 계열 모션이 아니면 남기지 않는다.
  /// 이미 본 모션이면 그대로 둔다. 처음 봤으면 true.
  Future<bool> recordMove(String speciesId, PetMove move) async {
    if (!DexRules.countsMove(speciesId, move)) return false;
    return _db.transaction(() async {
      final seen =
          await (_db.select(_db.dexSeen)..where(
                (d) =>
                    d.speciesId.equals(speciesId) &
                    d.kind.equals(DexKind.move.name) &
                    d.value.equals(move.name),
              ))
              .getSingleOrNull();
      if (seen != null) return false;
      await _db
          .into(_db.dexSeen)
          .insert(
            DexSeenCompanion.insert(
              speciesId: speciesId,
              kind: DexKind.move.name,
              value: move.name,
              seenAt: _now(),
            ),
          );
      return true;
    });
  }

  /// 앱에 있는 계열마다 도감 쪽.
  Future<List<DexPage>> pages() async {
    final pets = await _db.select(_db.pets).get();
    final skins = {
      for (final i in await (_db.select(
        _db.ownedItems,
      )..where((i) => i.kind.equalsValue(ItemKind.skin))).get())
        i.itemId,
    };
    final seen = <String, Set<String>>{};
    for (final r in await (_db.select(
      _db.dexSeen,
    )..where((d) => d.kind.equals(DexKind.move.name))).get()) {
      (seen[r.speciesId] ??= {}).add(r.value);
    }
    return [
      for (final s in allSpecies)
        DexRules.page(_input(s.id, pets, skins, seen[s.id] ?? const {})),
    ];
  }

  Future<int> percent() async => DexRules.percent(await pages());

  DexInput _input(
    String speciesId,
    List<Pet> allPets,
    Set<String> ownedSkins,
    Set<String> seenMoves,
  ) {
    final pets = [
      for (final p in allPets)
        if (p.speciesId == speciesId) p,
    ];
    final speciesSkins = skinsFor(speciesId);
    var maxStage = 0;
    var best = 0;
    for (final p in pets) {
      final stage = PetRules.stageFor(stage: p.stage, affection: p.exp);
      if (stage > maxStage) maxStage = stage;
      if (p.exp > best) best = p.exp;
    }
    return DexInput(
      speciesId: speciesId,
      adopted: pets.isNotEmpty,
      maxStage: maxStage,
      skinCount: speciesSkins.length,
      skinsOwned: speciesSkins.where((s) => ownedSkins.contains(s.id)).length,
      seenMoves: seenMoves,
      foodKnown: pets.any((p) => p.favoriteFoodKnown),
      roomKnown: pets.any((p) => p.favoriteBackgroundKnown),
      categoryKnown: pets.any((p) => p.favoriteCategoryKnown),
      bestAffection: best,
    );
  }
}

final dexServiceProvider = Provider<DexService>(
  (ref) => DexService(ref.watch(appDatabaseProvider), ref.watch(nowProvider)),
);
