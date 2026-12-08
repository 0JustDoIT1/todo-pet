import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/text/josa.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/main_tab.dart';
import '../data/pet_service.dart';
import '../../shop/domain/shop_items.dart';
import '../domain/foods.dart';
import '../domain/pet_rules.dart';
import '../domain/pet_skins.dart';
import '../../shop/ui/shop_providers.dart';
import 'pet_providers.dart';
import 'diary_screen.dart';
import '../../home/ui/room_background.dart';
import '../domain/pet_expression_rules.dart';
import 'pet_sprite.dart';
import 'stat_bar.dart';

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
      appBar: AppBar(title: const Text('내 펫')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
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
    final soft = text.bodySmall?.copyWith(color: context.palette.inkSoft);
    // 함께하는 펫은 지금 시각까지 줄어든 값, 다른 펫은 멈춘 값
    final view = active ? ref.watch(activePetProvider).value : null;
    final mood = view?.mood ?? pet.mood;
    final hunger = view?.hunger ?? pet.hunger;
    final next = PetRules.nextAffectionGoal(
      stage: pet.stage,
      affection: pet.exp,
    );
    final food = _favoriteFoodItem(pet);
    final ownedIds = {
      for (final i
          in ref.watch(ownedItemsProvider).value ?? const <OwnedItem>[])
        i.itemId,
    };
    final ownedSkins = [
      for (final s in skinsFor(pet.speciesId))
        if (ownedIds.contains(s.id)) s,
    ];

    final card = Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: active ? context.palette.pinkSoft : context.palette.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.palette.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 12,
            children: [
              PetSprite(
                speciesId: pet.speciesId,
                stage: pet.stage,
                skinId: pet.skinId,
                size: 64,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Row(
                      spacing: 6,
                      children: [
                        Flexible(
                          child: Text(
                            pet.name,
                            style: text.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text('${pet.stage}단계', style: soft),
                        if (PetRules.bondLevel(pet.exp) > 0)
                          _BondBadge(level: PetRules.bondLevel(pet.exp)),
                        if (active) const _ActiveBadge(),
                      ],
                    ),
                    StatBar(
                      leading: const EmoteIcon(Emote.heart, size: 24),
                      label: '애정도',
                      value: pet.exp,
                      // 마지막 단계는 게이지를 가득 채운다.
                      max: next ?? math.max(pet.exp, 1),
                      color: context.palette.affection,
                      caption: next == null ? '${pet.exp}' : '${pet.exp}/$next',
                    ),
                  ],
                ),
              ),
              if (!active)
                Icon(
                  open ? Icons.expand_less : Icons.expand_more,
                  color: context.palette.inkSoft,
                ),
            ],
          ),
          if (open) ...[
            StatBar(
              leading: const EmoteIcon(Emote.note, size: 24),
              label: '기분',
              value: mood,
              color: context.palette.mood,
            ),
            StatBar(
              leading: const EmoteIcon(Emote.food, size: 24),
              label: '배고픔',
              value: hunger,
              color: context.palette.hunger,
            ),
            // 좋아하는 먹이·방: 그림 칸 2개. 모르면 도트 '?'이고 누르면 알아내는 방법 (PRD 3.12)
            Row(
              spacing: 8,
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
                Expanded(
                  child: _TasteTile(
                    caption: '좋아하는 방',
                    image: _favoriteRoomId(pet) == null
                        ? null
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.asset(
                              roomBackgroundAsset(_favoriteRoomId(pet)!),
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              filterQuality: FilterQuality.none,
                            ),
                          ),
                    name: _favoriteRoomId(pet) == null
                        ? null
                        : backgroundName(_favoriteRoomId(pet)!),
                    hint: '방을 바꿔 보면 좋아하는 방을 알게 돼요',
                  ),
                ),
              ],
            ),
            // 색상: 기본색 + 산 색상. 고른 것은 분홍 테두리 (PRD 3.8)
            if (ownedSkins.isNotEmpty)
              Row(
                spacing: 6,
                children: [
                  Icon(
                    Icons.palette_outlined,
                    size: 18,
                    color: context.palette.ink,
                  ),
                  for (final skin in <PetSkin?>[null, ...ownedSkins])
                    _SkinTile(
                      pet: pet,
                      skin: skin,
                      selected: skin?.id == skinById(pet.skinId)?.id,
                      onTap: () => _wear(context, ref, pet, skin?.id),
                    ),
                ],
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('이름'),
                  onPressed: () => _rename(context, ref, pet),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: const Text('일기'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DiaryScreen(pet: pet),
                    ),
                  ),
                ),
                if (!active)
                  FilledButton.tonal(
                    onPressed: () => _switch(context, ref, pet),
                    child: const Text('함께하기'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    if (active) return card;
    return Semantics(
      button: true,
      expanded: _open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _open = !_open),
        child: card,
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
      ..showSnackBar(SnackBar(content: Text(message)));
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
        ..showSnackBar(SnackBar(content: Text(e.message)));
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
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// 좋아하는 먹이·방 한 칸.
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
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: context.palette.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.palette.line, width: 1.5),
      ),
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
        ..showSnackBar(SnackBar(content: Text(hint))),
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
  });

  final Pet pet;

  /// null이면 기본색.
  final PetSkin? skin;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: skin?.name ?? '기본색',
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
          child: Center(
            child: PetSprite(
              speciesId: pet.speciesId,
              stage: pet.stage,
              skinId: skin?.id,
              size: 36,
            ),
          ),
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
