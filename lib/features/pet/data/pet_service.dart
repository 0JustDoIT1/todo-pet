import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import '../../points/data/point_service.dart';
import '../../points/domain/point_reason.dart';
import '../../shop/domain/shop_items.dart';
import '../../todo/domain/categories.dart';
import '../../shop/domain/theme_set_rules.dart';
import '../domain/behavior_rules.dart';
import '../../todo/domain/todo_enums.dart';
import '../domain/foods.dart';
import '../domain/life_time_rules.dart';
import '../domain/pet_event_kind.dart';
import '../domain/pet_rules.dart';
import '../domain/pet_skins.dart';
import '../domain/species.dart';
import '../domain/taste_rules.dart';

/// 화면에 보여줄 펫 상태 (시간 경과 반영).
class PetView {
  const PetView({required this.pet, required this.stats});

  final Pet pet;
  final PetStats stats;

  int get hunger => stats.hungerValue;
  int get mood => stats.moodValue;
  int get affection => pet.exp;
  PetExpression get expression => PetRules.expression(stats);
}

/// 먹이 결과.
class FeedResult {
  const FeedResult({
    required this.view,
    required this.grewUp,
    this.favorite = false,
    this.discoveredFavorite = false,
    this.hungerGain = 0,
    this.affectionGain = 0,
    this.themeRoom = false,
  });

  final PetView view;

  /// 테마 방에서 그 테마 먹이를 먹었는지 (기분 +5·큰 하트, PRD 3.31).
  final bool themeRoom;

  /// 이번 먹이로 오른 배고픔·애정도 (화면 숫자, 먹는 모습 뒤에 떠오름).
  final int hungerGain;
  final int affectionGain;

  /// 이번 먹이로 단계가 올랐는지.
  final bool grewUp;

  /// 좋아하는 먹이였는지 (PRD 3.12).
  final bool favorite;

  /// 이번에 처음 좋아하는 먹이인 걸 알게 됐는지.
  final bool discoveredFavorite;
}

/// 새 펫의 취향 고르기. 테스트에서 바꿔 끼운다.
typedef TastePicker = ({String foodId, String backgroundId}) Function();

/// 무작위 취향 (PRD 3.12): 먹이 등급 하나, 기본 방 포함 배경 하나.
TastePicker randomTaste([Random? random]) {
  final r = random ?? Random();
  return () => (
    foodId: TasteRules.pickFood(r),
    backgroundId: TasteRules.pickBackground(r, allBackgroundIds),
  );
}

/// 새 펫의 좋아하는 할일 카테고리 고르기 (PRD 3.12). 테스트에서 바꿔 끼운다.
typedef CategoryPicker = String Function();

/// 무작위 좋아하는 할일 카테고리 ('기타' 제외).
CategoryPicker randomCategory([Random? random]) {
  final r = random ?? Random();
  return () => TasteRules.pickCategory(r);
}

/// 새 펫의 성격 고르기 (PRD 3.18). 테스트에서 바꿔 끼운다.
typedef PersonalityPicker = Personality Function();

/// 무작위 성격.
PersonalityPicker randomPersonality([Random? random]) {
  final r = random ?? Random();
  return () => BehaviorRules.pickPersonality(r);
}

/// 펫 생성·먹이·탭·교체·취향·성격 (PRD 3.3, 3.12, 3.18).
/// 입양·성장·취향 발견·먹이는 일기장용 펫 이벤트로 남긴다 (PRD 3.13).
/// 배고픔·기분은 읽을 때 계산하고, 값이 바뀌는 동작에서만 저장한다.
/// 기분 감소는 장착한 배경이 좋아하는 배경이면 줄어들므로, 배경을 바꾸기 전에
/// [checkpointActive]로 지금 수치를 저장한다.
/// pets.exp 컬럼은 애정도로 쓴다.
class PetService {
  PetService(
    this._db,
    this._points,
    this._now, [
    TastePicker? pickTaste,
    PersonalityPicker? pickPersonality,
    CategoryPicker? pickCategory,
  ]) : _pickTaste = pickTaste ?? randomTaste(),
       _pickPersonality = pickPersonality ?? randomPersonality(),
       _pickCategory = pickCategory ?? randomCategory();

  final AppDatabase _db;
  final PointService _points;
  final DateTime Function() _now;
  final TastePicker _pickTaste;
  final PersonalityPicker _pickPersonality;
  final CategoryPicker _pickCategory;

  /// 펫을 만든다(온보딩 선택·입양). 활성 펫이 없으면 활성으로 정한다.
  Future<int> create({required String speciesId, required String name}) =>
      _db.transaction(() async {
        if (speciesById(speciesId) == null) throw const UnknownSpecies();
        final cleanName = PetRules.validateName(name);
        final owned = await (_db.select(
          _db.pets,
        )..where((p) => p.speciesId.equals(speciesId))).getSingleOrNull();
        if (owned != null) throw const PetAlreadyOwned();

        final taste = _pickTaste();
        final id = await _db
            .into(_db.pets)
            .insert(
              PetsCompanion.insert(
                speciesId: speciesId,
                name: cleanName,
                mood: PetRules.initialStat,
                hunger: PetRules.initialStat,
                lastUpdatedAt: _now(),
                favoriteFoodId: Value(taste.foodId),
                favoriteBackgroundId: Value(taste.backgroundId),
                personality: Value(_pickPersonality().name),
                favoriteCategoryId: Value(_pickCategory()),
              ),
            );
        await _event(id, PetEventKind.adopted);
        final profile = await _profile();
        if (profile.activePetId == null) {
          await _setProfileActive(id);
        }
        return id;
      });

  /// 아직 없는 시작 종을 포인트로 입양한다 (PRD 3.3). 활성 펫은 바꾸지 않는다.
  /// 종·이름 검증, 포인트 지출, 펫 생성은 한 트랜잭션이라 하나라도 실패하면 모두 취소된다.
  Future<int> adopt({required String speciesId, required String name}) =>
      _db.transaction(() async {
        final id = await create(speciesId: speciesId, name: name);
        await _points.spend(
          price: PetRules.adoptionPrice,
          reason: PointReason.adoption,
          itemId: speciesId,
        );
        return id;
      });

  /// 활성 펫의 현재 상태. 펫이 없으면 null.
  Future<PetView?> activePet() async {
    final id = (await _profile()).activePetId;
    if (id == null) return null;
    return _view(await _withStage(await _getPet(id)));
  }

  /// 보유한 모든 펫 (활성 펫이 아닌 펫은 수치가 멈춰 있다).
  Future<List<Pet>> allPets() async => [
    for (final p in await _db.select(_db.pets).get())
      await _withStage(await _withTaste(p)),
  ];

  /// 가진 먹이 개수 (등급 id → 개수). 없는 등급은 빠져 있다 (PRD 3.5).
  Future<Map<String, int>> foodStock() async => {
    for (final r in await _db.select(_db.foodStock).get()) r.foodId: r.count,
  };

  /// 먹이를 사서 보관한다. 배가 불러도 살 수 있다. 포인트 지출과 개수 증가는 한 트랜잭션.
  /// 산 뒤 그 먹이 개수를 돌려준다.
  Future<int> buyFood(String foodId) => _db.transaction(() async {
    final food = foodById(foodId);
    if (food == null) throw const FoodNotFound();
    await _points.spend(
      price: food.price,
      reason: PointReason.food,
      itemId: food.id,
    );
    final count = ((await foodStock())[food.id] ?? 0) + 1;
    await _db
        .into(_db.foodStock)
        .insertOnConflictUpdate(
          FoodStockCompanion.insert(foodId: food.id, count: count),
        );
    return count;
  });

  /// 가진 먹이 하나를 활성 펫에게 준다. 없으면 [NoFoodInStock], 배가 부르면 [PetFull].
  /// 개수 감소와 펫 갱신은 한 트랜잭션.
  Future<FeedResult> feed(String foodId) => _db.transaction(() async {
    final food = foodById(foodId);
    if (food == null) throw const FoodNotFound();
    final pet = await _activeOrThrow();
    final stats = await _current(pet);
    if (!PetRules.canFeed(stats)) throw const PetFull();

    final have = (await foodStock())[food.id] ?? 0;
    if (have <= 0) throw const NoFoodInStock();
    if (have == 1) {
      await (_db.delete(
        _db.foodStock,
      )..where((f) => f.foodId.equals(food.id))).go();
    } else {
      await (_db.update(_db.foodStock)..where((f) => f.foodId.equals(food.id)))
          .write(FoodStockCompanion(count: Value(have - 1)));
    }

    // 좋아하는 먹이는 등급으로 본다: 테마 먹이도 그 등급이면 좋아함 (PRD 3.31).
    final favorite = pet.favoriteFoodId == food.tier;
    final effect = TasteRules.foodEffect(food, favorite: favorite);
    final equipped =
        (await _profile()).equippedBackgroundId ?? defaultBackgroundId;
    final themeRoom =
        food.isTheme && shopItemById(equipped)?.theme.name == food.themeId;
    var after = PetRules.afterFood(stats, food, favorite: favorite);
    if (themeRoom) {
      after = PetStats(
        hunger: after.hunger,
        mood: (after.mood + themeRoomMoodBonus).clamp(
          0.0,
          PetRules.maxStat.toDouble(),
        ),
      );
    }
    // 먹이로 오르는 애정도는 하루 상한까지만 (PRD 3.3). 넘으면 배고픔·기분만 오른다.
    final daily = _daily(pet);
    final gain = PetRules.cappedGain(
      effect.affection,
      usedToday: daily.food,
      limit: PetRules.dailyFoodAffection,
    );
    final affection = pet.exp + gain;
    final stage = PetRules.stageFor(stage: pet.stage, affection: affection);
    await _save(pet.id, after, exp: affection, stage: stage);
    await _saveDaily(pet.id, food: daily.food + gain, todo: daily.todo);
    await _event(pet.id, PetEventKind.fed, food.id);
    await _recordGrowth(pet.id, from: pet.stage, to: stage);
    await _recordBond(pet.id, from: pet.exp, to: affection);
    final discovered = favorite && !pet.favoriteFoodKnown;
    if (discovered) {
      await (_db.update(_db.pets)..where((p) => p.id.equals(pet.id))).write(
        const PetsCompanion(favoriteFoodKnown: Value(true)),
      );
      await _event(pet.id, PetEventKind.foundFood, food.tier);
    }
    return FeedResult(
      view: await _view(await _getPet(pet.id)),
      grewUp: stage > pet.stage,
      favorite: favorite,
      discoveredFavorite: discovered,
      hungerGain: after.hungerValue - stats.hungerValue,
      affectionGain: gain,
      themeRoom: themeRoom,
    );
  });

  /// 할 일 1개를 끝냈을 때 함께하는 펫의 애정도를 올린다 (PRD 3.3, Phase 5).
  /// 하루 상한까지만 오르고, 완료를 취소해도 빼지 않는다. 오른 양을 돌려준다(펫이 없으면 0).
  /// 배고픔·기분과 갱신 시각은 건드리지 않는다.
  Future<int> gainFromTodo() => _db.transaction(() async {
    final id = (await _profile()).activePetId;
    if (id == null) return 0;
    final pet = await _getPet(id);
    final daily = _daily(pet);
    final gain = PetRules.cappedGain(
      PetRules.todoAffection,
      usedToday: daily.todo,
      limit: PetRules.dailyTodoAffection,
    );
    if (gain == 0) return 0;
    final affection = pet.exp + gain;
    final stage = PetRules.stageFor(stage: pet.stage, affection: affection);
    await (_db.update(_db.pets)..where((p) => p.id.equals(pet.id))).write(
      PetsCompanion(exp: Value(affection), stage: Value(stage)),
    );
    await _saveDaily(pet.id, food: daily.food, todo: daily.todo + gain);
    await _recordGrowth(pet.id, from: pet.stage, to: stage);
    await _recordBond(pet.id, from: pet.exp, to: affection);
    return gain;
  });

  /// 탭 반응. 반응은 항상 하고, 기분·애정도는 1시간 쿨타임·하루 10회까지만 오른다.
  /// 이번 탭으로 수치가 올랐으면 true.
  Future<bool> tap() => _db.transaction(() async {
    final pet = await _activeOrThrow();
    final today = dateKey(_now());
    if (!PetRules.canGainFromTap(
      tapCount: pet.tapCount,
      tapDate: pet.tapDate,
      today: today,
      lastGainAt: pet.lastTapGainAt,
      now: _now(),
    )) {
      return false;
    }

    final stats = await _current(pet);
    final after = PetStats(
      hunger: stats.hunger,
      mood: (stats.mood + PetRules.tapMood).clamp(0, 100).toDouble(),
    );
    final affection = pet.exp + PetRules.tapAffection;
    final stage = PetRules.stageFor(stage: pet.stage, affection: affection);
    await _save(
      pet.id,
      after,
      exp: affection,
      stage: stage,
      tapCount:
          PetRules.tapsToday(
            tapCount: pet.tapCount,
            tapDate: pet.tapDate,
            today: today,
          ) +
          1,
      tapDate: today,
      lastTapGainAt: _now(),
    );
    await _recordGrowth(pet.id, from: pet.stage, to: stage);
    await _recordBond(pet.id, from: pet.exp, to: affection);
    return true;
  });

  /// 활성 펫 교체. 이전 펫은 지금 수치로 저장해 멈추고,
  /// 새 펫은 갱신 시각만 지금으로 옮겨 비활성 기간을 감소에서 뺀다.
  /// 새 펫이 지금 방을 좋아하는 걸 이번에 알게 됐으면 true (PRD 3.12).
  Future<bool> setActive(int petId) => _db.transaction(() async {
    final next = await _getPet(petId);
    final currentId = (await _profile()).activePetId;
    if (currentId == petId) return false;

    if (currentId != null) {
      final current = await _getPet(currentId);
      await _save(current.id, await _current(current));
    }
    await (_db.update(_db.pets)..where((p) => p.id.equals(next.id))).write(
      PetsCompanion(lastUpdatedAt: Value(_now())),
    );
    await _setProfileActive(next.id);
    return await discoverFavoriteBackground() != null;
  });

  /// 오늘 아직 축하하지 않았으면 활성 펫에 축하 이벤트를 남기고 true (PRD 3.18).
  /// 오늘 이미 축하했거나(어느 펫이든) 활성 펫이 없으면 false.
  Future<bool> celebrateToday() => _db.transaction(() async {
    final id = (await _profile()).activePetId;
    if (id == null) return false;
    final done =
        await (_db.select(_db.petEvents)
              ..where(
                (e) =>
                    e.kind.equalsValue(PetEventKind.celebrated) &
                    e.date.equals(dateKey(_now())),
              )
              ..limit(1))
            .getSingleOrNull();
    if (done != null) return false;
    await _event(id, PetEventKind.celebrated);
    return true;
  });

  /// 테마 방에서 지낸 날 (PRD 3.33): 함께하는 펫에게 오늘 한 번 테마를 남긴다.
  /// [backgroundId]가 테마 배경이 아니거나 오늘 이미 남겼으면 아무것도 하지 않는다.
  Future<void> noteRoomTheme(String? backgroundId) => _db.transaction(() async {
    final theme = ThemeSetRules.ofBackground(backgroundId)?.theme;
    final id = (await _profile()).activePetId;
    if (theme == null || id == null) return;
    final done =
        await (_db.select(_db.petEvents)
              ..where(
                (e) =>
                    e.petId.equals(id) &
                    e.kind.equalsValue(PetEventKind.roomTheme) &
                    e.date.equals(dateKey(_now())),
              )
              ..limit(1))
            .getSingleOrNull();
    if (done != null) return;
    await _event(id, PetEventKind.roomTheme, theme.name);
  });

  /// 생활 리듬 맞추기 (PRD 3.26). 이번 주 월요일 전 14일 동안 할 일을 가장 많이 끝낸
  /// 시간대로 함께하는 펫의 생활 시간대를 바꾸고 펫 이벤트를 남긴다. 일주일에 한 번까지.
  /// 바뀌었으면 펫 이름과 새 시간대, 아니면 null.
  Future<({String petName, LifeTime lifeTime})?> adaptRhythm() =>
      _db.transaction(() async {
        final id = (await _profile()).activePetId;
        if (id == null) return null;
        final pet = await _getPet(id);
        final now = _now();
        if (!RhythmRules.canChange(
          changedOn: pet.lifeTimeChangedOn,
          today: now,
        )) {
          return null;
        }
        // 어느 요일에 열어도 이번 주 월요일 기준(그 전 14일)으로 본다.
        final monday = DateTime(
          now.year,
          now.month,
          now.day - (now.weekday - DateTime.monday),
        );
        final from = DateTime(
          monday.year,
          monday.month,
          monday.day - RhythmRules.lookbackDays,
        );
        final done =
            await (_db.select(_db.todoOccurrences)..where(
                  (o) =>
                      o.status.equalsValue(OccurrenceStatus.completed) &
                      o.completedAt.isBiggerOrEqualValue(from) &
                      o.completedAt.isSmallerThanValue(monday),
                ))
                .get();
        final next = RhythmRules.adapt(
          completedHours: [
            for (final o in done)
              if (o.completedAt case final at?) at.hour,
          ],
          current: LifeTimeRules.of(
            speciesId: pet.speciesId,
            stored: pet.lifeTime,
          ),
        );
        if (next == null) return null;
        await (_db.update(_db.pets)..where((p) => p.id.equals(pet.id))).write(
          PetsCompanion(
            lifeTime: Value(next.name),
            lifeTimeChangedOn: Value(dateKey(now)),
          ),
        );
        await _event(pet.id, PetEventKind.lifeTimeChanged, next.name);
        return (petName: pet.name, lifeTime: next);
      });

  /// 활성 펫의 지금 수치를 저장한다. 배경을 바꾸기 직전에 불러, 바꾸기 전까지의
  /// 기분 감소를 그때 배경 기준으로 확정한다 (PRD 3.12).
  Future<void> checkpointActive() async {
    final id = (await _profile()).activePetId;
    if (id == null) return;
    final pet = await _getPet(id);
    await _save(pet.id, await _current(pet));
  }

  /// 활성 펫이 지금 장착한 배경을 좋아하는데 아직 몰랐으면 알게 하고 펫 이름을 돌려준다.
  /// 이미 알았거나 좋아하는 배경이 아니면 null.
  Future<String?> discoverFavoriteBackground() async {
    final profile = await _profile();
    final id = profile.activePetId;
    if (id == null) return null;
    final pet = await _getPet(id);
    final equipped = profile.equippedBackgroundId ?? defaultBackgroundId;
    if (pet.favoriteBackgroundKnown || pet.favoriteBackgroundId != equipped) {
      return null;
    }
    await (_db.update(_db.pets)..where((p) => p.id.equals(pet.id))).write(
      const PetsCompanion(favoriteBackgroundKnown: Value(true)),
    );
    await _event(pet.id, PetEventKind.foundBackground, equipped);
    return pet.name;
  }

  /// 활성 펫이 좋아하는 할일 카테고리가 [categoryIds](방금 끝낸 할일들) 안에 있는지
  /// 알려 준다 (PRD 3.12). 있고 아직 몰랐으면 알게 하고 펫 이벤트를 남긴다.
  /// 좋아하는 카테고리가 없으면 null.
  Future<({String petName, String categoryId, bool discovered})?>
  favoriteCategoryDone(Iterable<String?> categoryIds) async {
    final id = (await _profile()).activePetId;
    if (id == null) return null;
    final pet = await _getPet(id);
    final favorite = pet.favoriteCategoryId;
    if (favorite == null || !categoryIds.contains(favorite)) return null;
    final discovered = !pet.favoriteCategoryKnown;
    if (discovered) {
      await (_db.update(_db.pets)..where((p) => p.id.equals(pet.id))).write(
        const PetsCompanion(favoriteCategoryKnown: Value(true)),
      );
      await _event(pet.id, PetEventKind.foundCategory, favorite);
    }
    return (petName: pet.name, categoryId: favorite, discovered: discovered);
  }

  /// 색상 입히기 (PRD 3.8). [skinId]가 null이면 기본색. 산 색상만, 그 펫 계열 색상만 입는다.
  Future<void> wearSkin(int petId, String? skinId) async {
    final pet = await _getPet(petId);
    if (skinId != null) {
      final skin = skinById(skinId);
      if (skin == null || skin.speciesId != pet.speciesId) {
        throw const ItemNotFound();
      }
      final owned = await (_db.select(
        _db.ownedItems,
      )..where((i) => i.itemId.equals(skinId))).getSingleOrNull();
      if (owned == null) throw const ItemNotOwned();
    }
    await (_db.update(_db.pets)..where((p) => p.id.equals(petId))).write(
      PetsCompanion(skinId: Value(skinId)),
    );
  }

  /// 이름 변경.
  Future<void> rename(int petId, String name) async {
    final cleanName = PetRules.validateName(name);
    await _getPet(petId);
    await (_db.update(_db.pets)..where((p) => p.id.equals(petId))).write(
      PetsCompanion(name: Value(cleanName)),
    );
  }

  /// 지금 수치. 좋아하는 배경이 장착돼 있으면 기분이 덜 줄어든다 (PRD 3.12).
  Future<PetStats> _current(Pet pet) async {
    final equipped =
        (await _profile()).equippedBackgroundId ?? defaultBackgroundId;
    return PetRules.decayed(
      hunger: pet.hunger,
      mood: pet.mood,
      lastUpdatedAt: pet.lastUpdatedAt,
      now: _now(),
      moodRate: TasteRules.moodPerHour(
        favoriteBackgroundId: pet.favoriteBackgroundId,
        equippedBackgroundId: equipped,
      ),
    );
  }

  Future<PetView> _view(Pet pet) async =>
      PetView(pet: pet, stats: await _current(pet));

  /// 취향(v7 전에 입양한 펫)이나 성격(v13 전), 좋아하는 할일(v15 전)이 비어 있으면
  /// 무작위로 정해 저장한다 (PRD 3.12, 3.18).
  Future<Pet> _withTaste(Pet pet) async {
    if (pet.favoriteFoodId != null &&
        pet.favoriteBackgroundId != null &&
        Personality.byId(pet.personality) != null &&
        categoryById(pet.favoriteCategoryId) != null) {
      return pet;
    }
    final taste = _pickTaste();
    final food = pet.favoriteFoodId ?? taste.foodId;
    final background = pet.favoriteBackgroundId ?? taste.backgroundId;
    final personality =
        Personality.byId(pet.personality)?.name ?? _pickPersonality().name;
    final category = categoryById(pet.favoriteCategoryId) != null
        ? pet.favoriteCategoryId!
        : _pickCategory();
    await (_db.update(_db.pets)..where((p) => p.id.equals(pet.id))).write(
      PetsCompanion(
        favoriteFoodId: Value(food),
        favoriteBackgroundId: Value(background),
        personality: Value(personality),
        favoriteCategoryId: Value(category),
      ),
    );
    return pet.copyWith(
      favoriteFoodId: Value(food),
      favoriteBackgroundId: Value(background),
      personality: Value(personality),
      favoriteCategoryId: Value(category),
    );
  }

  /// 읽을 때도 애정도로 단계를 다시 계산해 오른 단계를 저장한다 (PRD 3.7).
  /// 수치·갱신 시각은 건드리지 않는다.
  Future<Pet> _withStage(Pet pet) async {
    final stage = PetRules.stageFor(stage: pet.stage, affection: pet.exp);
    if (stage == pet.stage) return pet;
    await (_db.update(_db.pets)..where((p) => p.id.equals(pet.id))).write(
      PetsCompanion(stage: Value(stage)),
    );
    await _recordGrowth(pet.id, from: pet.stage, to: stage);
    return pet.copyWith(stage: stage);
  }

  /// 펫 이벤트 1건 (PRD 3.13).
  Future<void> _event(int petId, PetEventKind kind, [String? value]) => _db
      .into(_db.petEvents)
      .insert(
        PetEventsCompanion.insert(
          petId: petId,
          kind: kind,
          value: Value(value),
          date: dateKey(_now()),
          createdAt: _now(),
        ),
      );

  /// [from]에서 [to]로 오른 단계마다 성장 이벤트를 남긴다.
  Future<void> _recordGrowth(
    int petId, {
    required int from,
    required int to,
  }) async {
    for (var s = from + 1; s <= to; s++) {
      await _event(petId, PetEventKind.grew, '$s');
    }
  }

  /// 애정도가 [from]에서 [to]로 오르며 새로 된 단짝 단계·우정 레벨마다 이벤트를 남긴다 (PRD 3.7).
  Future<void> _recordBond(
    int petId, {
    required int from,
    required int to,
  }) async {
    for (
      var l = PetRules.bondLevel(from) + 1;
      l <= PetRules.bondLevel(to);
      l++
    ) {
      await _event(petId, PetEventKind.bonded, '$l');
    }
    for (
      var l = PetRules.friendshipLevel(from) + 1;
      l <= PetRules.friendshipLevel(to);
      l++
    ) {
      await _event(petId, PetEventKind.friendLevel, '$l');
    }
  }

  /// 오늘 먹이·할 일로 이미 오른 애정도 (날짜가 바뀌었으면 0).
  ({int food, int todo}) _daily(Pet pet) {
    final today = dateKey(_now());
    return (
      food: PetRules.usedToday(
        date: pet.affectionDate,
        sum: pet.foodAffectionToday,
        today: today,
      ),
      todo: PetRules.usedToday(
        date: pet.affectionDate,
        sum: pet.todoAffectionToday,
        today: today,
      ),
    );
  }

  Future<void> _saveDaily(int petId, {required int food, required int todo}) =>
      (_db.update(_db.pets)..where((p) => p.id.equals(petId))).write(
        PetsCompanion(
          affectionDate: Value(dateKey(_now())),
          foodAffectionToday: Value(food),
          todoAffectionToday: Value(todo),
        ),
      );

  Future<void> _save(
    int petId,
    PetStats stats, {
    int? exp,
    int? stage,
    int? tapCount,
    String? tapDate,
    DateTime? lastTapGainAt,
  }) => (_db.update(_db.pets)..where((p) => p.id.equals(petId))).write(
    PetsCompanion(
      hunger: Value(stats.hungerValue),
      mood: Value(stats.moodValue),
      lastUpdatedAt: Value(_now()),
      exp: exp == null ? const Value.absent() : Value(exp),
      stage: stage == null ? const Value.absent() : Value(stage),
      tapCount: tapCount == null ? const Value.absent() : Value(tapCount),
      tapDate: tapDate == null ? const Value.absent() : Value(tapDate),
      lastTapGainAt: lastTapGainAt == null
          ? const Value.absent()
          : Value(lastTapGainAt),
    ),
  );

  Future<Pet> _activeOrThrow() async {
    final id = (await _profile()).activePetId;
    if (id == null) throw const PetNotFound();
    return _getPet(id);
  }

  Future<Pet> _getPet(int id) async {
    final pet = await (_db.select(
      _db.pets,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (pet == null) throw const PetNotFound();
    return _withTaste(pet);
  }

  Future<UserProfileData> _profile() => _db.select(_db.userProfile).getSingle();

  Future<void> _setProfileActive(int petId) => _db
      .update(_db.userProfile)
      .write(UserProfileCompanion(activePetId: Value(petId)));
}

final petServiceProvider = Provider<PetService>(
  (ref) => PetService(
    ref.watch(appDatabaseProvider),
    ref.watch(pointServiceProvider),
    ref.watch(nowProvider),
  ),
);
