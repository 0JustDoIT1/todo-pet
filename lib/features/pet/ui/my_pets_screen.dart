import '../../todo/ui/todo_providers.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../rewards/ui/reward_providers.dart';
import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/text/josa.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/main_tab.dart';
import '../data/pet_service.dart';
import '../../shop/domain/shop_items.dart';
import '../domain/behavior_rules.dart';
import '../domain/foods.dart';
import '../domain/pet_rules.dart';
import '../domain/pet_skins.dart';
import '../../shop/data/item_service.dart';
import '../../shop/domain/pet_flair.dart';
import '../../shop/domain/pet_wear.dart';
import '../domain/prop_play_rules.dart';
import '../../shop/ui/item_images.dart';
import 'pet_flair_widgets.dart';
import '../../shop/ui/card_frame.dart';
import '../../shop/ui/shop_providers.dart';
import 'pet_providers.dart';
import 'dex_screen.dart';
import 'diary_screen.dart';
import '../../home/ui/room_background.dart';
import '../../todo/domain/categories.dart';
import '../../todo/ui/category_style.dart';
import '../domain/pet_expression_rules.dart';
import 'pet_sprite.dart';
import 'stat_bar.dart';
import '../../../core/ui/app_toast.dart';

/// 내 펫 (PRD 3.3·3.13): 보유 펫마다 그림·이름·단계·애정도, 펼치면 기분·배고픔·
/// 좋아하는 먹이·방과 함께하기·이름 바꾸기·일기.
/// 홈 맨 위 줄 '내 펫' 버튼으로 연다. 입양은 상점 '펫' 탭에서 한다.
class MyPetsScreen extends ConsumerWidget {
  const MyPetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pets = ref.watch(ownedPetsProvider).value ?? const <Pet>[];
    final activeId = ref.watch(activePetProvider).value?.pet.id;
    // 함께하는 펫을 맨 위에
    final sorted = [
      ...pets.where((p) => p.id == activeId),
      ...pets.where((p) => p.id != activeId),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('내 펫'),
        actions: [
          // 도감 (PRD 3.26)
          TextButton.icon(
            icon: const Icon(Icons.menu_book_rounded),
            label: const Text('도감'),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const DexScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // 고른 칭호 (PRD 3.24). 고르기는 통계 '기록' 탭에서.
          const _TitleLine(),
          for (final pet in sorted) ...[
            _PetCard(pet: pet, active: pet.id == activeId),
            const SizedBox(height: 12),
          ],
          // 입양은 상점 '펫' 탭에서
          Center(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('입양하러 가기'),
              onPressed: () {
                ref.read(mainTabProvider.notifier).select(MainTab.shop);
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 펫 카드: 그림·이름·단계·애정도·함께하는지. 함께하는 펫은 기분·배고픔과 버튼이
/// 늘 보이고, 다른 펫은 눌러서 펼치면 보인다. 다른 펫의 수치는 함께하지 않는 동안
/// 멈춰 있으므로 저장된 값 그대로다 (PRD 3.3).
class _PetCard extends ConsumerStatefulWidget {
  const _PetCard({required this.pet, required this.active});

  final Pet pet;
  final bool active;

  @override
  ConsumerState<_PetCard> createState() => _PetCardState();
}

class _PetCardState extends ConsumerState<_PetCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final pet = widget.pet;
    final active = widget.active;
    final open = active || _open;
    final text = Theme.of(context).textTheme;
    // 함께하는 펫은 지금 시각까지 줄어든 값, 다른 펫은 멈춘 값
    final view = active ? ref.watch(activePetProvider).value : null;
    final mood = view?.mood ?? pet.mood;
    final hunger = view?.hunger ?? pet.hunger;
    final next = PetRules.nextAffectionGoal(
      stage: pet.stage,
      affection: pet.exp,
    );
    final food = _favoriteFoodItem(pet);
    final category = pet.favoriteCategoryKnown
        ? categoryById(pet.favoriteCategoryId)
        : null;
    final ownedIds = {
      for (final i
          in ref.watch(ownedItemsProvider).value ?? const <OwnedItem>[])
        i.itemId,
    };
    // 카드 테두리·펫 꾸밈 (PRD 3.25·3.27): 산 것은 모든 펫이 함께 쓰고, 펫마다 따로 고른다.
    final ownedFrames = [
      for (final f in cardFrames)
        if (ownedIds.contains(f.id)) f,
    ];
    List<PetFlair> ownedFlairs(FlairSlot slot) => [
      for (final f in petFlairs)
        if (f.slot == slot && ownedIds.contains(f.id)) f,
    ];
    final flairRows = [
      (FlairSlot.trail, Icons.pets_rounded, pet.trailId, '없음'),
      (FlairSlot.aura, Icons.auto_awesome_rounded, pet.auraId, '없음'),
      (FlairSlot.bubble, Icons.chat_bubble_outline_rounded, pet.bubbleId, '기본'),
    ];
    // 전용 자리: 가진 소품 중 쉬는 소품(방석·침대 같은 것)
    final ownedBeds = [
      for (final i in shopItems)
        if (i.kind == ItemKind.prop &&
            ownedIds.contains(i.id) &&
            PetBedRules.canBeBed(i.id))
          i,
    ];
    final frame = cardFrameById(pet.cardFrameId);
    final ownedSkins = [
      for (final s in skinsFor(pet.speciesId))
        if (ownedIds.contains(s.id)) s,
    ];

    final palette = context.palette;
    final roomId = _favoriteRoomId(pet);
    // 우정 레벨 꾸밈 (PRD 3.7): Lv 2 카드 테두리, Lv 4 이름 장식, Lv 10 평생 친구 배지
    final friendLevel = PetRules.friendshipLevel(pet.exp);
    Widget vline() => Container(
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: palette.line,
    );

    final card = Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: palette.paper,
        borderRadius: BorderRadius.circular(22),
        // 고른 테두리가 있으면 그 테두리를 그리고(아래 CustomPaint), 없으면 우정 Lv 2 금빛
        border: Border.all(
          color: frame != null
              ? Colors.transparent
              : friendLevel >= 2
              ? palette.coin
              : active
              ? palette.pink.withValues(alpha: 0.45)
              : palette.line,
          width: frame != null || friendLevel >= 2 ? 3 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.line.withValues(alpha: 0.6),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          // 머리: 동그란 바탕 위 펫 + 이름·단계·배지
          Row(
            spacing: 12,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.pinkSoft,
                ),
                alignment: Alignment.center,
                child: PetSprite(
                  speciesId: pet.speciesId,
                  stage: pet.stage,
                  skinId: pet.skinId,
                  size: 64,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (friendLevel >= 4)
                          const EmoteIcon(Emote.sparkle, size: 20),
                        Text(
                          pet.name,
                          style: text.titleLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                        _Pill(
                          '${pet.stage}단계',
                          color: palette.cardHighest,
                          textColor: palette.inkSoft,
                        ),
                        // 성격 (PRD 3.18)
                        if (Personality.byId(pet.personality) case final p?)
                          _Pill(
                            p.label,
                            color: palette.sageSoft,
                            textColor: palette.ink,
                          ),
                        if (PetRules.bondLevel(pet.exp) > 0)
                          _BondBadge(level: PetRules.bondLevel(pet.exp)),
                        if (friendLevel >= PetRules.maxFriendshipLevel)
                          _Pill(
                            '평생 친구',
                            color: palette.coin,
                            textColor: palette.ink,
                          )
                        else if (friendLevel > 0)
                          _Pill(
                            'Lv $friendLevel',
                            color: palette.pinkSoft,
                            textColor: palette.ink,
                          ),
                        if (active) const _ActiveBadge(),
                      ],
                    ),
                    // 접힌 카드는 애정도만 한 줄로
                    if (!open)
                      StatBar(
                        leading: const EmoteIcon(Emote.heart, size: 24),
                        label: '애정도',
                        value: pet.exp,
                        max: next ?? math.max(pet.exp, 1),
                        color: palette.affection,
                        caption: next == null
                            ? '${pet.exp}'
                            : '${pet.exp}/$next',
                      ),
                  ],
                ),
              ),
              if (!active)
                Icon(
                  open ? Icons.expand_less : Icons.chevron_right,
                  color: palette.inkSoft,
                ),
            ],
          ),
          if (open) ...[
            Divider(height: 1, color: palette.line),
            // 애정도 | 기분 | 배고픔
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _StatColumn(
                      emote: Emote.heart,
                      label: '애정도',
                      caption: next == null ? '${pet.exp}' : '${pet.exp}/$next',
                      value: pet.exp,
                      max: next ?? math.max(pet.exp, 1),
                      color: palette.affection,
                    ),
                  ),
                  vline(),
                  Expanded(
                    child: _StatColumn(
                      emote: Emote.note,
                      label: '기분',
                      value: mood,
                      color: palette.mood,
                    ),
                  ),
                  vline(),
                  Expanded(
                    child: _StatColumn(
                      emote: Emote.food,
                      label: '배고픔',
                      value: hunger,
                      color: palette.hunger,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: palette.line),
            // 좋아하는 먹이 | 좋아하는 방. 모르면 도트 '?'이고 누르면 알아내는 방법 (PRD 3.12)
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _TasteTile(
                      caption: '좋아하는 먹이',
                      image: food != null
                          ? FoodIcon(food, stage: pet.stage, size: 32)
                          : null,
                      name: food?.nameFor(pet.stage),
                      hint: '먹이를 주다 보면 좋아하는 먹이를 알게 돼요',
                    ),
                  ),
                  vline(),
                  Expanded(
                    child: _TasteTile(
                      caption: '좋아하는 방',
                      image: roomId == null
                          ? null
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.asset(
                                roomBackgroundAsset(roomId),
                                width: 32,
                                height: 32,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                filterQuality: FilterQuality.none,
                              ),
                            ),
                      name: roomId == null ? null : backgroundName(roomId),
                      hint: '방을 바꿔 보면 좋아하는 방을 알게 돼요',
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: palette.line),
            // 좋아하는 할 일 (PRD 3.12, Phase 4)
            _TasteTile(
              caption: '좋아하는 할 일',
              image: category == null
                  ? null
                  : Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: categoryStyle(category.id).$2,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        categoryStyle(category.id).$1,
                        size: 20,
                        color: const Color(0xFF5A4636),
                      ),
                    ),
              name: category?.name,
              hint: '할 일을 끝내다 보면 좋아하는 할 일을 알게 돼요',
            ),
            // 색상 (PRD 3.8): 기본색 + 3색을 모두 보여 주고, 안 산 색은 자물쇠와 가격.
            // 누르면 미리 보고 사서 바로 입는다. 고른 것은 분홍 테두리.
            if (skinsFor(pet.speciesId).isNotEmpty)
              Row(
                spacing: 6,
                children: [
                  Icon(Icons.palette_outlined, size: 18, color: palette.ink),
                  for (final skin in <PetSkin?>[
                    null,
                    ...skinsFor(pet.speciesId),
                  ])
                    _SkinTile(
                      pet: pet,
                      skin: skin,
                      locked: skin != null && !ownedSkins.contains(skin),
                      selected: skin?.id == skinById(pet.skinId)?.id,
                      onTap: skin != null && !ownedSkins.contains(skin)
                          ? () => _buySkin(context, ref, pet, skin)
                          : () => _wear(context, ref, pet, skin?.id),
                    ),
                ],
              ),
            // 카드 테두리: 기본 + 교환소에서 바꾼 테두리
            if (ownedFrames.isNotEmpty)
              _WearRow(
                icon: Icons.crop_din_rounded,
                children: [
                  for (final f in <CardFrame?>[null, ...ownedFrames])
                    _WearTile(
                      label: f?.name ?? '기본 테두리',
                      selected: f?.id == frame?.id,
                      onTap: () => _setFrame(context, ref, pet, f?.id),
                      child: f == null
                          ? Icon(Icons.block_rounded, color: palette.inkSoft)
                          : CardFramePreview(f.style, size: 36),
                    ),
                ],
              ),
            // 톡톡 효과·주변 반짝임·생각 풍선: 없음(기본) + 가진 것
            for (final (slot, icon, current, none) in flairRows)
              if (ownedFlairs(slot).isNotEmpty)
                _WearRow(
                  icon: icon,
                  children: [
                    for (final f in <PetFlair?>[null, ...ownedFlairs(slot)])
                      _WearTile(
                        label: f?.name ?? none,
                        selected: f?.id == flairById(current)?.id,
                        onTap: () => _runWear(
                          context,
                          ref,
                          () => ref
                              .read(itemServiceProvider)
                              .setFlair(pet.id, slot, f?.id),
                        ),
                        child: f == null
                            ? Icon(Icons.block_rounded, color: palette.inkSoft)
                            : FlairPreview(
                                f,
                                size: 36,
                                speciesId: pet.speciesId,
                              ),
                      ),
                  ],
                ),
            // 전용 자리: 졸릴 때 방에 놓인 그 소품 위에서 잔다
            if (ownedBeds.isNotEmpty)
              _WearRow(
                icon: Icons.bed_rounded,
                children: [
                  for (final b in <ShopItem?>[null, ...ownedBeds])
                    _WearTile(
                      label: b?.name ?? '없음',
                      selected:
                          b?.id ==
                          (ownedBeds.any((x) => x.id == pet.bedPropId)
                              ? pet.bedPropId
                              : null),
                      onTap: () => _runWear(
                        context,
                        ref,
                        () =>
                            ref.read(itemServiceProvider).setBed(pet.id, b?.id),
                      ),
                      child: b == null
                          ? Icon(Icons.block_rounded, color: palette.inkSoft)
                          : PropImage(b.id, size: 36),
                    ),
                ],
              ),
            Divider(height: 1, color: palette.line),
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('이름 바꾸기'),
                      onPressed: () => _rename(context, ref, pet),
                    ),
                  ),
                  vline(),
                  Expanded(
                    child: TextButton.icon(
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('일기 보기'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DiaryScreen(pet: pet),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 함께하기는 아래 넓은 버튼 (한 줄에 셋을 두면 글자가 줄바꿈된다)
            if (!active)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: () => _switch(context, ref, pet),
                  child: const Text('함께하기'),
                ),
              ),
          ],
        ],
      ),
    );
    final framed = frame == null
        ? card
        : CustomPaint(
            foregroundPainter: CardFramePainter(frame.style),
            child: card,
          );
    if (active) return framed;
    return Semantics(
      button: true,
      expanded: _open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _open = !_open),
        child: framed,
      ),
    );
  }

  /// 알게 된 좋아하는 먹이. 모르면 null.
  static FoodItem? _favoriteFoodItem(Pet pet) =>
      pet.favoriteFoodKnown && pet.favoriteFoodId != null
      ? foodById(pet.favoriteFoodId!)
      : null;

  /// 알게 된 좋아하는 방 id. 모르면 null.
  static String? _favoriteRoomId(Pet pet) =>
      pet.favoriteBackgroundKnown ? pet.favoriteBackgroundId : null;

  Future<void> _switch(BuildContext context, WidgetRef ref, Pet pet) async {
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      final likesRoom = await ref.read(petServiceProvider).setActive(pet.id);
      message = likesRoom
          ? '함께하는 펫: ${pet.name} · ${Josa.topic(pet.name)} 이 방을 정말 좋아해요!'
          : '함께하는 펫: ${pet.name}';
    } on AppException catch (e) {
      message = e.message;
    }
    ref.invalidate(activePetProvider);
    ref.invalidate(ownedPetsProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(appToast(message));
  }

  Future<void> _wear(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
    String? skinId,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(petServiceProvider).wearSkin(pet.id, skinId);
    } on AppException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(appToast(e.message, kind: ToastKind.error));
    }
    ref.invalidate(activePetProvider);
    ref.invalidate(ownedPetsProvider);
  }

  /// 안 산 색상: 그 색으로 미리 보고 사서 바로 입힌다 (PRD 3.8).
  Future<void> _buySkin(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
    PetSkin skin,
  ) async {
    final balance = ref.read(balanceProvider).value ?? 0;
    const price = PetSkinRules.price;
    final enough = balance >= price;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(skin.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            PetSprite(
              speciesId: pet.speciesId,
              stage: pet.stage,
              skinId: skin.id,
              size: 112,
            ),
            Text(enough ? '$price P로 사서 바로 입혀요' : '포인트가 부족해요 ($price P)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: enough ? () => Navigator.pop(context, true) : null,
            child: const Text('사고 입히기'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await runItemAction(context, ref, () async {
      await ref.read(itemServiceProvider).buySkin(skin.id);
      await ref.read(petServiceProvider).wearSkin(pet.id, skin.id);
      return null; // 칩 숫자·입은 색으로 보임
    });
  }

  Future<void> _setFrame(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
    String? frameId,
  ) => _runWear(
    context,
    ref,
    () => ref.read(itemServiceProvider).setCardFrame(pet.id, frameId),
  );

  Future<void> _runWear(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on AppException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(appToast(e.message, kind: ToastKind.error));
    }
    ref.invalidate(activePetProvider);
    ref.invalidate(ownedPetsProvider);
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Pet pet) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: pet.name),
    );
    if (name == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      await ref.read(petServiceProvider).rename(pet.id, name);
      message = '이름을 바꿨어요';
    } on AppException catch (e) {
      message = e.message;
    }
    ref.invalidate(activePetProvider);
    ref.invalidate(ownedPetsProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(appToast(message));
  }
}

/// 좋아하는 먹이·방 한 칸.
/// 게이지 한 칸(세로): 도트 아이콘·이름(·숫자) 아래 막대.
class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.emote,
    required this.label,
    required this.value,
    required this.color,
    this.max = 100,
    this.caption,
  });

  final Emote emote;
  final String label;
  final int value;
  final int max;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        spacing: 6,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              EmoteIcon(emote, size: 24),
              Flexible(
                child: Text(
                  label,
                  style: text.labelLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Container(
            height: 10,
            decoration: BoxDecoration(
              color: palette.cream,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: palette.line, width: 1.2),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (value / max).clamp(0, 1).toDouble(),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
          Text(
            caption ?? '$value',
            style: text.labelMedium?.copyWith(
              fontFamily: displayFont,
              fontWeight: FontWeight.w400,
              color: palette.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

/// 작은 둥근 꼬리표 (단계·성격).
class _Pill extends StatelessWidget {
  const _Pill(this.text, {required this.color, required this.textColor});

  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(color: textColor),
    ),
  );
}

/// 좋아하는 먹이·방 칸: 왼쪽 그림(모르면 도트 '?'), 오른쪽 작은 제목과 이름.
/// 모를 때 누르면 알아내는 방법을 잠깐 보여준다.
class _TasteTile extends StatelessWidget {
  const _TasteTile({
    required this.caption,
    required this.image,
    required this.name,
    required this.hint,
  });

  final String caption;
  final Widget? image;
  final String? name;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final known = image != null && name != null;
    final tile = Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        spacing: 8,
        children: [
          known ? image! : const EmoteIcon(Emote.question, size: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caption,
                  style: text.labelSmall?.copyWith(
                    color: context.palette.inkSoft,
                  ),
                ),
                Text(
                  known ? name! : '아직 몰라요',
                  style: text.labelLarge?.copyWith(
                    color: known ? null : context.palette.inkSoft,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (known) return tile;
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(appToast(hint)),
      child: tile,
    );
  }
}

/// 단짝 보상 하트 배지 (PRD 3.7): 친한 친구 1개, 단짝 2개.
class _BondBadge extends StatelessWidget {
  const _BondBadge({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) => Semantics(
    label: level >= 2 ? '단짝' : '친한 친구',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < level; i++)
          Icon(Icons.favorite, size: 16, color: context.palette.pink),
      ],
    ),
  );
}

/// 색상 한 칸: 그 색 1단계… 지금 단계 그림. 고른 것은 분홍 테두리.
class _SkinTile extends StatelessWidget {
  const _SkinTile({
    required this.pet,
    required this.skin,
    required this.selected,
    required this.onTap,
    this.locked = false,
  });

  final Pet pet;

  /// null이면 기본색.
  final PetSkin? skin;
  final bool selected;

  /// 아직 안 산 색: 흐리게 + 자물쇠·가격.
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: locked
        ? '${skin?.name} ${PetSkinRules.price}P'
        : skin?.name ?? '기본색',
    excludeSemantics: true,
    child: Material(
      color: selected ? context.palette.pinkSoft : context.palette.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? context.palette.pink : context.palette.line,
          width: selected ? 3 : 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: locked ? 0.45 : 1,
                child: PetSprite(
                  speciesId: pet.speciesId,
                  stage: pet.stage,
                  skinId: skin?.id,
                  size: 36,
                ),
              ),
              if (locked)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Icon(
                    Icons.lock_rounded,
                    size: 14,
                    color: context.palette.ink,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 카드 테두리·액세서리 고르는 줄: 아이콘 + 가로로 넘기는 칸.
class _WearRow extends StatelessWidget {
  const _WearRow({required this.icon, required this.children});

  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Icon(icon, size: 18, color: context.palette.ink),
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(spacing: 6, children: children),
        ),
      ),
    ],
  );
}

/// 고르는 칸 하나. 고른 것은 분홍 테두리 (색상 칸과 같은 모양).
class _WearTile extends StatelessWidget {
  const _WearTile({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: Tooltip(
      message: label,
      child: Material(
        color: selected ? context.palette.pinkSoft : context.palette.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? context.palette.pink : context.palette.line,
            width: selected ? 3 : 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox.square(dimension: 44, child: Center(child: child)),
        ),
      ),
    ),
  );
}

/// '함께하는 중' 표시.
class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
    decoration: BoxDecoration(
      color: context.palette.pink,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      '함께하는 중',
      style: Theme.of(
        context,
      ).textTheme.labelSmall?.copyWith(color: Colors.white),
    ),
  );
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('이름 바꾸기'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: PetRules.nameMaxLength,
      decoration: const InputDecoration(labelText: '이름'),
      onSubmitted: (v) => Navigator.pop(context, v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('취소'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('저장'),
      ),
    ],
  );
}

/// 내 펫 화면 맨 위 칭호. 고르지 않았으면 숨긴다.
class _TitleLine extends ConsumerWidget {
  const _TitleLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(titleProvider).value;
    if (title == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
          decoration: BoxDecoration(
            color: context.palette.butter,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: context.palette.ink, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              const Icon(Icons.military_tech_rounded, size: 18),
              Text(title.title, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
