import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../../../core/ui/pill_tab_bar.dart';
import '../../pet/data/pet_service.dart';
import '../../pet/domain/foods.dart';
import '../../pet/domain/pet_rules.dart';
import '../../pet/domain/species.dart';
import '../../pet/ui/pet_actions.dart';
import '../../pet/ui/pet_flair_widgets.dart';
import '../../pet/ui/pet_picker_sheet.dart';
import '../../pet/ui/pet_providers.dart';
import '../../pet/ui/pet_sprite.dart';
import '../../rewards/ui/reward_providers.dart';
import '../../rewards/ui/reward_widgets.dart';
import '../../store/ui/point_shop_sheet.dart';
import '../../todo/ui/todo_providers.dart';
import '../data/item_service.dart';
import '../domain/limited_rules.dart';
import '../domain/pet_flair.dart';
import '../domain/pet_wear.dart';
import '../domain/shop_items.dart';
import 'card_frame.dart';
import 'item_preview_screen.dart';
import 'item_images.dart';
import 'shop_providers.dart';

/// 상점 (PRD 3.8): 먹이(사서 보관, 홈 돌보기에서 줌) / 꾸미기(계절·테마 카드 → 묶음 화면에서 배경·소품)
/// / 펫(입양·색상·액세서리. 교체·이름 변경은 내 펫 화면) / 교환소(발자국).
/// 포인트 묶음·광고 제거는 오른쪽 위 포인트 칩을 누르면 (PRD 3.20).
/// 배경 장착과 소품 배치는 홈 '꾸미기'에서 한다.
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider).value ?? 0;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('상점'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: PointPillButton(balance),
            ),
          ],
          bottom: const PillTabBar(labels: ['먹이', '꾸미기', '펫', '교환소']),
        ),
        body: _TabRequestListener(
          child: TabBarView(
            children: [
              _FoodTab(balance: balance),
              const _DecorTab(),
              _PetTab(balance: balance),
              const _ExchangeTab(),
            ],
          ),
        ),
      ),
    );
  }
}

/// 다른 화면에서 상점의 특정 탭을 열어 달라고 하면([shopTabRequestProvider]) 그 탭으로 옮긴다.
class _TabRequestListener extends ConsumerWidget {
  const _TabRequestListener({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void go(int? tab) {
      if (tab == null) return;
      DefaultTabController.of(context).animateTo(tab);
      ref.read(shopTabRequestProvider.notifier).done();
    }

    ref.listen(shopTabRequestProvider, (_, tab) => go(tab));
    final pending = ref.read(shopTabRequestProvider);
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => go(pending));
    }
    return child;
  }
}

class _FoodTab extends ConsumerWidget {
  const _FoodTab({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(activePetProvider).value;
    final stock = ref.watch(foodStockProvider).value ?? const <String, int>{};
    // 메뉴는 함께하는 펫의 단계를 따른다 (PRD 3.3). 펫이 없으면 1단계 메뉴.
    final stage = pet?.pet.stage ?? 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const SizedBox(height: 8),
        _Grid(
          children: [
            for (final f in foods)
              _ItemCard(
                image: FoodIcon(f, stage: stage, size: 64),
                name: f.nameFor(stage),
                detail: '배고픔 +${f.hunger}\n기분 +${f.mood}',
                owned: stock[f.id] ?? 0,
                price: f.price,
                onBuy: balance < f.price
                    ? null
                    : () => buyFood(context, ref, f, stage: stage),
              ),
          ],
        ),
        // 테마 먹이는 테마 소제목 아래 (PRD 3.31). 그림이 있는 것만 판다.
        for (final theme in ItemTheme.values)
          if (themeFoodsOnSale.where((f) => f.themeId == theme.name).toList()
              case final list when list.isNotEmpty) ...[
            const SizedBox(height: 16),
            MenuTitle(theme.label),
            const SizedBox(height: 8),
            _Grid(
              children: [
                for (final f in list)
                  _ItemCard(
                    image: FoodIcon(f, stage: stage, size: 64),
                    name: f.nameFor(stage),
                    detail: '배고픔 +${f.hunger}\n기분 +${f.mood}',
                    owned: stock[f.id] ?? 0,
                    price: f.price,
                    onBuy: balance < f.price
                        ? null
                        : () => buyFood(context, ref, f, stage: stage),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

class _PetTab extends ConsumerWidget {
  const _PetTab({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pets = ref.watch(ownedPetsProvider).value ?? const <Pet>[];
    final owned = <String>{for (final p in pets) p.speciesId};
    final ownedItems = {
      for (final i in ref.watch(ownedItemsProvider).value ?? const []) i.itemId,
    };
    final adoptable = allSpecies.where((s) => !owned.contains(s.id));
    // 무지개 발자국 미리 보기는 함께하는 펫 발 모양
    final speciesId =
        ref.watch(activePetProvider).value?.pet.speciesId ?? 'cat';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const MenuTitle('입양'),
        const SizedBox(height: 8),
        // 시작 계열을 모두 입양하면 안내만 보여준다 (PRD 3.3).
        if (adoptable.isEmpty)
          const _Notice('모두 함께하고 있어요')
        else ...[
          _Grid(
            children: [
              for (final s in adoptable)
                _ItemCard(
                  image: PetSprite(speciesId: s.id, stage: 1, size: 72),
                  name: s.defaultName,
                  price: PetRules.adoptionPrice,
                  buttonLabel: '보기',
                  // 자세히 보기에서 자라는 모습(2·3단계 실루엣)을 보고 입양한다 (PRD 3.3).
                  onBuy: () => _showDetail(context, ref, s, owned),
                ),
            ],
          ),
        ],
        // 펫 꾸밈 (PRD 3.27): 톡톡 효과·주변 반짝임. 지금 계절 것은 맨 앞, 일반은 가격 순, 다른 계절은 뒤.
        for (final (title, slot) in [
          ('톡톡 효과', FlairSlot.trail),
          ('주변 반짝임', FlairSlot.aura),
        ]) ...[
          const SizedBox(height: 16),
          MenuTitle(title),
          const SizedBox(height: 8),
          _Grid(
            children: [
              for (final f in _flairsInOrder(slot, ref.read(nowProvider)()))
                _ItemCard(
                  rarity: f.season != null
                      ? ItemRarity.rare
                      : ItemRarity.common,
                  image: FlairPreview(f, size: 64, speciesId: speciesId),
                  name: f.name,
                  price: f.price!,
                  buttonLabel: ownedItems.contains(f.id) ? '보유 중' : '구매',
                  onBuy: ownedItems.contains(f.id) || balance < f.price!
                      ? null
                      : () => runItemAction(context, ref, () async {
                          await ref.read(itemServiceProvider).buyFlair(f.id);
                          return '${f.name} -${f.price}P';
                        }),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static List<PetFlair> _flairsInOrder(FlairSlot slot, DateTime now) {
    final seasons = seasonThemesOrdered(now);
    final open = LimitedRules.open(now).length;
    final all = shopFlairs(slot, seasons);
    // 일반 꾸밈은 가격 순서로, 같은 가격은 원래(추가한) 순서 그대로.
    final general = [
      for (final f in all)
        if (f.season == null) f,
    ];
    final added = {for (var i = 0; i < general.length; i++) general[i].id: i};
    general.sort(
      (a, b) => a.price != b.price
          ? a.price!.compareTo(b.price!)
          : added[a.id]!.compareTo(added[b.id]!),
    );
    bool inSeasons(PetFlair f, Iterable<LimitedPeriod> ps) =>
        ps.contains(f.season);
    return [
      for (final f in all)
        if (inSeasons(f, seasons.take(open))) f,
      ...general,
      for (final f in all)
        if (inSeasons(f, seasons.skip(open))) f,
    ];
  }

  /// 입양 자세히 보기: 1단계 → 2단계 → 3단계(2·3단계는 실루엣), 가격, 입양 버튼.
  Future<void> _showDetail(
    BuildContext context,
    WidgetRef ref,
    PetSpecies species,
    Set<String> owned,
  ) async {
    final adopt = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (context) {
        final text = Theme.of(context).textTheme;
        final enough = balance >= PetRules.adoptionPrice;
        // 펫 시트 한 칸(64픽셀)이 화면 픽셀 정수 배가 되게(도트가 고르게)
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final petSize = (76 * dpr / 64).floor().clamp(1, 100) * 64 / dpr;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            24 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(
                // 종류(고양이 등)는 화면에 쓰지 않는다. 펫은 이름으로만 (2026-12-03)
                species.defaultName,
                style: text.titleLarge,
                textAlign: TextAlign.center,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final stage in [1, 2, 3]) ...[
                    if (stage > 1)
                      Icon(
                        Icons.arrow_forward,
                        size: 20,
                        color: context.palette.inkSoft,
                      ),
                    _DetailPet(
                      label: '$stage단계',
                      child: PetSprite(
                        speciesId: species.id,
                        stage: stage,
                        size: petSize,
                        // 자라는 모습은 키우면서 알게 되도록 2·3단계는 실루엣
                        silhouette: stage > 1,
                      ),
                    ),
                  ],
                ],
              ),
              FilledButton(
                onPressed: enough ? () => Navigator.pop(context, true) : null,
                child: Text(
                  enough
                      ? '${PetRules.adoptionPrice}P로 입양하기'
                      : '입양까지 ${PetRules.adoptionPrice - balance}P 남았어요',
                ),
              ),
            ],
          ),
        );
      },
    );
    if (adopt == true && context.mounted) {
      await _adopt(context, ref, owned, species.id);
    }
  }

  Future<void> _adopt(
    BuildContext context,
    WidgetRef ref,
    Set<String> owned,
    String speciesId,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showPetPicker(
      context,
      excludeSpecies: owned,
      initialSpecies: speciesId,
    );
    if (choice == null) return;
    String message;
    try {
      await ref
          .read(petServiceProvider)
          .adopt(speciesId: choice.speciesId, name: choice.name);
      message = '입양 완료: ${choice.name} -${PetRules.adoptionPrice}P';
    } on AppException catch (e) {
      message = e.message;
    }
    ref.invalidate(ownedPetsProvider);
    ref.invalidate(balanceProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// 교환소 탭 (PRD 3.25): 할 일로 모은 발자국으로만 바꾼다. 같은 것은 한 번만.
class _ExchangeTab extends ConsumerWidget {
  const _ExchangeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ownedItems = {
      for (final i in ref.watch(ownedItemsProvider).value ?? const []) i.itemId,
    };
    final footprints = ref.watch(footprintBalanceProvider).value ?? 0;
    final all = [
      ...exchangeItems(),
      for (final f in exchangeFlairs)
        (id: f.id, name: f.name, footprints: f.footprints!),
      for (final p in exchangeProps)
        (id: p.id, name: p.name, footprints: p.footprints!),
    ];
    // 구역마다 발자국 수 순서로, 같은 수는 원래(추가한) 순서 그대로.
    final added = {for (var i = 0; i < all.length; i++) all[i].id: i};
    all.sort(
      (a, b) => a.footprints != b.footprints
          ? a.footprints.compareTo(b.footprints)
          : added[a.id]!.compareTo(added[b.id]!),
    );
    final speciesId =
        ref.watch(activePetProvider).value?.pet.speciesId ?? 'cat';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // 발자국 잔액만 오른쪽 위에 (안내 문장 없음, 2026-12-18)
        const Align(alignment: Alignment.centerRight, child: FootprintCount()),
        // 내 펫 카드 / 생각 풍선 / 펫 꾸밈 / 방에 놓는 것으로 구역을 나눈다.
        for (final (title, list) in [
          (
            '카드 테두리',
            [
              for (final e in all)
                if (cardFrameById(e.id) != null) e,
            ],
          ),
          (
            '생각 풍선',
            [
              for (final e in all)
                if (flairById(e.id)?.slot == FlairSlot.bubble) e,
            ],
          ),
          (
            '톡톡 효과·반짝임',
            [
              for (final e in all)
                if (flairById(e.id) case final f?
                    when f.slot != FlairSlot.bubble)
                  e,
            ],
          ),
          (
            '소품',
            [
              for (final e in all)
                if (flairById(e.id) == null && cardFrameById(e.id) == null) e,
            ],
          ),
        ])
          if (list.isNotEmpty) ...[
            const SizedBox(height: 4),
            MenuTitle(title),
            const SizedBox(height: 8),
            _Grid(
              children: [
                for (final e in list)
                  _ItemCard(
                    image: switch ((cardFrameById(e.id), flairById(e.id))) {
                      (final f?, _) => CardFramePreview(f.style, size: 72),
                      (_, final fl?) => FlairPreview(
                        fl,
                        size: 64,
                        speciesId: speciesId,
                      ),
                      _ => PropImage(e.id),
                    },
                    name: e.name,
                    price: e.footprints,
                    priceWidget: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 3,
                      children: [
                        const FootprintIcon(size: 14),
                        Text(
                          '${e.footprints}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                    buttonLabel: ownedItems.contains(e.id) ? '보유 중' : '교환',
                    onBuy:
                        ownedItems.contains(e.id) || footprints < e.footprints
                        ? null
                        : () => runItemAction(context, ref, () async {
                            await ref.read(itemServiceProvider).exchange(e.id);
                            return '${e.name} 교환 · 발자국 -${e.footprints}';
                          }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

/// 꾸미기 탭 묶음 하나: 계절·기념일 테마(PRD 3.28)나 테마(PRD 3.8).
typedef _DecorGroup = ({
  String title,
  IconData icon,
  bool limited,
  List<ShopItem> items,
});

bool _inTheme(ShopItem i, ItemTheme t) =>
    i.limited == null && i.footprints == null && i.theme == t;

List<_DecorGroup> _decorGroups(DateTime now) {
  // 계절·기념일 테마 (PRD 3.28): 지금 기간 것은 맨 앞, 나머지는 일반 테마 뒤. 늘 판다.
  final seasons = seasonThemesOrdered(now);
  final open = LimitedRules.open(now).length;
  _DecorGroup season(LimitedPeriod p) => (
    title: p.label,
    icon: _periodIcon(p),
    limited: true,
    items: seasonItems(p),
  );
  return [
    for (final p in seasons.take(open)) season(p),
    ..._themeGroups(),
    for (final p in seasons.skip(open)) season(p),
  ];
}

List<_DecorGroup> _themeGroups() => [
  for (final t in ItemTheme.values)
    if (shopItems.any((i) => _inTheme(i, t)))
      (
        title: t.label,
        icon: _themeIcon(t),
        limited: false,
        items: [
          // 배경 먼저, 그다음 소품
          for (final kind in [ItemKind.background, ItemKind.prop])
            for (final i in shopItems)
              if (i.kind == kind && _inTheme(i, t)) i,
        ],
      ),
];

/// 꾸미기 탭 (PRD 3.8): 계절·기념일 테마와 테마 카드. 누르면 그 묶음의 배경·소품 화면으로 들어간다.
class _DecorTab extends ConsumerWidget {
  const _DecorTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = {
      for (final i in ref.watch(ownedItemsProvider).value ?? const []) i.itemId,
    };
    final groups = _decorGroups(ref.read(nowProvider)());
    return GridView.count(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.82,
      children: [
        for (final g in groups)
          _DecorGroupCard(
            group: g,
            ownedCount: g.items.where((i) => owned.contains(i.id)).length,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => _DecorGroupScreen(g)),
            ),
          ),
      ],
    );
  }
}

class _DecorGroupCard extends StatelessWidget {
  const _DecorGroupCard({
    required this.group,
    required this.ownedCount,
    required this.onTap,
  });

  final _DecorGroup group;
  final int ownedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final background = group.items
        .where((i) => i.kind == ItemKind.background)
        .firstOrNull;
    final props = group.items.where((i) => i.kind == ItemKind.prop).take(2);
    return Material(
      color: context.palette.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: context.palette.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: background != null
                          ? LayoutBuilder(
                              builder: (_, c) => Center(
                                child: BackgroundPreview(
                                  background.id,
                                  size: c.biggest.shortestSide,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final p in props)
                                  PropImage(p.id, size: 60),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              Row(
                spacing: 4,
                children: [
                  Icon(group.icon, size: 18, color: context.palette.inkSoft),
                  Expanded(
                    child: Text(
                      group.title,
                      style: text.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // 다 모으면 완성 표시 (PRD 3.30)
                  if (ownedCount == group.items.length)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: context.palette.sage,
                    )
                  else
                    Text(
                      '$ownedCount/${group.items.length}',
                      style: text.labelMedium?.copyWith(
                        color: context.palette.inkSoft,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 묶음 하나의 배경·소품 화면. 산 아이템은 '보유 중'. 장착·배치는 홈 '꾸미기'에서.
class _DecorGroupScreen extends ConsumerWidget {
  const _DecorGroupScreen(this.group);

  final _DecorGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider).value ?? 0;
    final owned = {
      for (final i in ref.watch(ownedItemsProvider).value ?? const []) i.itemId,
    };
    final sections = [
      for (final (kind, title) in [
        (ItemKind.background, '배경'),
        (ItemKind.prop, '소품'),
      ])
        if (group.items.any((i) => i.kind == kind))
          (
            title,
            [
              for (final i in group.items)
                if (i.kind == kind) i,
            ],
          ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(group.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: PointPillButton(balance),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final (title, list) in sections) ...[
            const SizedBox(height: 8),
            MenuTitle(title),
            const SizedBox(height: 8),
            _Grid(
              children: [
                for (final item in list)
                  _ItemCard(
                    image: item.kind == ItemKind.background
                        ? BackgroundPreview(item.id)
                        : PropImage(item.id),
                    name: item.name,
                    rarity: item.rarity,
                    // 사기 전에 내 방에 놓아 본다 (PRD 3.8)
                    onPreview: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ItemPreviewScreen(item: item),
                      ),
                    ),
                    price: item.price,
                    buttonLabel: owned.contains(item.id) ? '보유 중' : '구매',
                    onBuy: owned.contains(item.id) || balance < item.price
                        ? null
                        : () => runItemAction(context, ref, () async {
                            await ref.read(itemServiceProvider).buy(item.id);
                            return '${item.name} -${item.price}P';
                          }),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

IconData _periodIcon(LimitedPeriod period) => switch (period) {
  LimitedPeriod.spring => Icons.local_florist_outlined,
  LimitedPeriod.summer => Icons.wb_sunny_outlined,
  LimitedPeriod.autumn => Icons.eco_outlined,
  LimitedPeriod.winter => Icons.ac_unit,
  LimitedPeriod.seollal => Icons.celebration_outlined,
  LimitedPeriod.chuseok => Icons.nightlight_outlined,
  LimitedPeriod.christmas => Icons.park_outlined,
};

IconData _themeIcon(ItemTheme theme) => switch (theme) {
  ItemTheme.basic => Icons.home_outlined,
  ItemTheme.cafe => Icons.local_cafe_outlined,
  ItemTheme.camping => Icons.park_outlined,
  ItemTheme.winter => Icons.ac_unit,
  ItemTheme.hanok => Icons.temple_buddhist_outlined,
  ItemTheme.summer => Icons.pool_outlined,
  ItemTheme.playroom => Icons.toys_outlined,
  ItemTheme.study => Icons.menu_book_outlined,
  ItemTheme.greenhouse => Icons.local_florist_outlined,
  ItemTheme.bakery => Icons.bakery_dining_outlined,
  ItemTheme.music => Icons.piano_outlined,
  ItemTheme.workshop => Icons.handyman_outlined,
  ItemTheme.bathroom => Icons.bathtub_outlined,
};

/// 자세히 보기의 펫 그림 + 아래 이름표.
class _DetailPet extends StatelessWidget {
  const _DetailPet({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: [
      child,
      Text(label, style: Theme.of(context).textTheme.labelLarge),
    ],
  );
}

/// 탭 맨 위 안내 문장.
class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
        decoration: BoxDecoration(
          color: palette.sageSoft.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          spacing: 8,
          children: [
            Icon(Icons.info_outline_rounded, size: 18, color: palette.sage),
            Expanded(
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: palette.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 상품 카드 3열.
/// 희귀·에픽 표시 (PRD 3.8). 등급은 모양·가격만 다르다.
class _RarityBadge extends StatelessWidget {
  const _RarityBadge(this.rarity);

  final ItemRarity rarity;

  @override
  Widget build(BuildContext context) {
    final epic = rarity == ItemRarity.epic;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: epic ? context.palette.coin : context.palette.mood,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        epic ? '에픽' : '희귀',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppPalette.light.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    mainAxisSpacing: 10,
    crossAxisSpacing: 10,
    childAspectRatio: 0.5,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: children,
  );
}

/// 그림, 이름, 효과, 가격, 구매 버튼.
class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.image,
    required this.name,
    this.detail,
    required this.price,
    required this.onBuy,
    this.buttonLabel = '구매',
    this.rarity = ItemRarity.common,
    this.onPreview,
    this.owned,
    this.priceWidget,
  });

  /// 가격 자리에 보일 것 (교환소는 발자국). 없으면 'N P'.
  final Widget? priceWidget;

  /// 가진 개수 (먹이). 있으면 그림 오른쪽 위에 '×N'.
  final int? owned;

  /// 등급 (희귀·에픽이면 카드 위에 표시).
  final ItemRarity rarity;

  /// 미리 보기. 있으면 그림을 눌러도 열린다.
  final VoidCallback? onPreview;

  final Widget image;
  final String name;

  /// 효과·종류 한두 줄. 없으면 비운다.
  final String? detail;
  final int price;
  final VoidCallback? onBuy;
  final String buttonLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      decoration: BoxDecoration(
        color: context.palette.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.palette.line, width: 1.5),
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: onPreview,
                    child: Center(child: image),
                  ),
                ),
                if (rarity != ItemRarity.common)
                  Positioned(left: 0, top: 0, child: _RarityBadge(rarity)),
                if (owned case final n?)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: n > 0
                            ? context.palette.butter
                            : context.palette.cream,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: context.palette.line,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '×$n',
                        style: textTheme.labelMedium?.copyWith(
                          color: n > 0 ? null : context.palette.inkSoft,
                        ),
                      ),
                    ),
                  ),
                if (onPreview != null)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: IconButton(
                      onPressed: onPreview,
                      tooltip: '미리 보기',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.visibility_outlined,
                        size: 20,
                        color: context.palette.inkSoft,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text(name, style: textTheme.titleMedium),
          if (detail != null) ...[
            const SizedBox(height: 2),
            Text(
              detail!,
              style: textTheme.bodySmall?.copyWith(
                color: context.palette.inkSoft,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
          const SizedBox(height: 6),
          priceWidget ?? Text('$price P', style: textTheme.titleSmall),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: FilledButton(
              onPressed: onBuy,
              style: FilledButton.styleFrom(padding: EdgeInsets.zero),
              child: Text(buttonLabel),
            ),
          ),
        ],
      ),
    );
  }
}
