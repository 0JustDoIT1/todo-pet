import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../../../core/ui/pill_tab_bar.dart';
import '../../../core/ui/point_pill.dart';
import '../../pet/data/pet_service.dart';
import '../../pet/domain/pet_skins.dart';
import '../../pet/domain/foods.dart';
import '../../pet/domain/pet_rules.dart';
import '../../pet/domain/species.dart';
import '../../pet/ui/pet_actions.dart';
import '../../pet/ui/pet_picker_sheet.dart';
import '../../pet/ui/pet_providers.dart';
import '../../pet/ui/pet_sprite.dart';
import '../../rewards/ui/reward_providers.dart';
import '../../rewards/ui/reward_widgets.dart';
import '../../store/ui/point_shop_tab.dart';
import '../../todo/ui/todo_providers.dart';
import '../data/item_service.dart';
import '../domain/limited_rules.dart';
import '../domain/pet_wear.dart';
import '../domain/shop_items.dart';
import 'card_frame.dart';
import 'item_preview_screen.dart';
import 'item_images.dart';
import 'shop_providers.dart';

/// 상점 (PRD 3.8): 먹이(사서 보관, 홈 돌보기에서 줌) / 배경 / 소품 / 프리즈 / 펫(입양. 교체·이름 변경은 내 펫 화면)
/// / 포인트(Phase 4, 포인트 묶음·광고 제거, PRD 3.20).
/// 배경 장착과 소품 배치는 홈 '꾸미기'에서 한다.
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider).value ?? 0;

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('상점'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: PointPill(balance),
            ),
          ],
          bottom: const PillTabBar(
            labels: ['먹이', '배경', '소품', '프리즈', '펫', '포인트'],
          ),
        ),
        body: _TabRequestListener(
          child: TabBarView(
            children: [
              _FoodTab(balance: balance),
              _ItemTab(kind: ItemKind.background, balance: balance),
              _ItemTab(kind: ItemKind.prop, balance: balance),
              _FreezeTab(balance: balance),
              _PetTab(balance: balance),
              const PointShopTab(),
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
    final footprints = ref.watch(footprintBalanceProvider).value ?? 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const MenuTitle('입양'),
        const SizedBox(height: 8),
        // 시작 계열을 모두 입양하면 안내만 보여준다 (PRD 3.3).
        if (adoptable.isEmpty)
          const _Notice('모두 함께하고 있어요')
        else ...[
          if (balance < PetRules.adoptionPrice)
            _Notice('입양까지 ${PetRules.adoptionPrice - balance}P 남았어요'),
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
        // 색상 (PRD 3.8): 함께하고 있는 펫 계열의 색상만. 지금 단계 그림으로 보여준다.
        if (pets.any((p) => skinsFor(p.speciesId).isNotEmpty)) ...[
          const SizedBox(height: 16),
          const MenuTitle('색상'),
          const SizedBox(height: 8),
          _Grid(
            children: [
              for (final pet in pets)
                for (final skin in skinsFor(pet.speciesId))
                  _ItemCard(
                    image: PetSprite(
                      speciesId: pet.speciesId,
                      stage: pet.stage,
                      skinId: skin.id,
                      size: 72,
                    ),
                    name: skin.name,
                    detail: pet.name,
                    price: PetSkinRules.price,
                    buttonLabel: ownedItems.contains(skin.id) ? '보유 중' : '구매',
                    onBuy:
                        ownedItems.contains(skin.id) ||
                            balance < PetSkinRules.price
                        ? null
                        : () => runItemAction(context, ref, () async {
                            await ref
                                .read(itemServiceProvider)
                                .buySkin(skin.id);
                            return '${skin.name} -${PetSkinRules.price}P';
                          }),
                  ),
            ],
          ),
        ],
        // 액세서리 (PRD 3.27): 포인트로 사는 것. 그림이 들어온 것만 보인다.
        // 계절·기념일 한정 액세서리(PRD 3.28)는 그 기간에만 앞에 나온다.
        if (_pointAccessories.isNotEmpty) ...[
          const SizedBox(height: 16),
          const MenuTitle('액세서리'),
          const SizedBox(height: 8),
          _Grid(
            children: [
              for (final a in [
                ...limitedAccessoriesOpen(ref.read(nowProvider)()),
                ..._pointAccessories,
              ])
                _ItemCard(
                  rarity: a.limited != null
                      ? ItemRarity.rare
                      : ItemRarity.common,
                  detail: a.limited != null ? '${a.limited!.label} 한정' : null,
                  image: Image.asset(
                    a.asset,
                    width: 64,
                    height: 64,
                    filterQuality: FilterQuality.none,
                  ),
                  name: a.name,
                  price: a.price!,
                  buttonLabel: ownedItems.contains(a.id) ? '보유 중' : '구매',
                  onBuy: ownedItems.contains(a.id) || balance < a.price!
                      ? null
                      : () => runItemAction(context, ref, () async {
                          await ref
                              .read(itemServiceProvider)
                              .buyAccessory(a.id);
                          return '${a.name} -${a.price}P';
                        }),
                ),
            ],
          ),
        ],
        // 교환소 (PRD 3.25): 할 일로 모은 발자국으로만 바꾼다. 같은 것은 한 번만.
        const SizedBox(height: 16),
        const Row(
          children: [
            Expanded(child: MenuTitle('교환')),
            FootprintCount(),
          ],
        ),
        const SizedBox(height: 8),
        _Grid(
          children: [
            for (final e in [
              ...exchangeItems(),
              for (final p in exchangeProps)
                (id: p.id, name: p.name, footprints: p.footprints!),
            ])
              _ItemCard(
                image: switch ((cardFrameById(e.id), accessoryById(e.id))) {
                  (final f?, _) => CardFramePreview(f.style, size: 72),
                  (_, final a?) => Image.asset(
                    a.asset,
                    width: 64,
                    height: 64,
                    filterQuality: FilterQuality.none,
                  ),
                  _ => PropImage(e.id),
                },
                name: e.name,
                detail: cardFrameById(e.id) != null
                    ? '내 펫 카드 테두리'
                    : accessoryById(e.id) != null
                    ? null
                    : '소품',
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
                onBuy: ownedItems.contains(e.id) || footprints < e.footprints
                    ? null
                    : () => runItemAction(context, ref, () async {
                        await ref.read(itemServiceProvider).exchange(e.id);
                        return '${e.name} 교환 · 발자국 -${e.footprints}';
                      }),
              ),
          ],
        ),
      ],
    );
  }

  static final _pointAccessories = [
    for (final a in petAccessories)
      if (a.price != null &&
          a.limited == null &&
          accessoryArtReady.contains(a.id))
        a,
  ];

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

/// 배경·소품 탭. 산 아이템은 '보유 중'. 장착·배치는 홈 '꾸미기'에서.
class _ItemTab extends ConsumerWidget {
  const _ItemTab({required this.kind, required this.balance});

  final ItemKind kind;
  final int balance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = {
      for (final i in ref.watch(ownedItemsProvider).value ?? const []) i.itemId,
    };
    // 계절·기념일 한정은 맨 위 (PRD 3.28), 나머지는 테마 소제목 아래에 묶어 보여 준다 (PRD 3.8, Phase 4).
    final sections = [
      for (final (period, list) in limitedItemsOpen(
        kind,
        ref.read(nowProvider)(),
      ))
        ('${period.label} 한정', _periodIcon(period), list),
      for (final (theme, list) in itemsByTheme(kind))
        (theme.label, _themeIcon(theme), list),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final (title, icon, list) in sections) ...[
          const SizedBox(height: 12),
          SectionHeader(title: title, icon: icon),
          const SizedBox(height: 10),
          _Grid(
            children: [
              for (final item in list)
                _ItemCard(
                  image: kind == ItemKind.background
                      ? BackgroundPreview(item.id)
                      : PropImage(item.id),
                  name: item.name,
                  detail: kind == ItemKind.background ? '배경' : '소품',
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
};

/// 프리즈 탭 (PRD 3.6): 최대 2개, 날짜 넘김 때 자동으로 쓴다.
class _FreezeTab extends ConsumerWidget {
  const _FreezeTab({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(freezeCountProvider).value ?? 0;
    final full = !FreezeRules.canBuy(owned: count);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _Notice(
          '보유 $count/${FreezeRules.maxOwned}개. 습관을 하나도 못 한 날, '
          '다음 날 앱을 열 때 1개를 자동으로 써서 출석 스트릭을 지켜 줘요.',
        ),
        _Grid(
          children: [
            _ItemCard(
              image: const FreezeIcon(),
              name: '프리즈',
              detail: '출석 스트릭\n지키기',
              price: FreezeRules.price,
              buttonLabel: full ? '가득 참' : '구매',
              onBuy: full || balance < FreezeRules.price
                  ? null
                  : () => runItemAction(context, ref, () async {
                      await ref.read(itemServiceProvider).buyFreeze();
                      return '프리즈 -${FreezeRules.price}P';
                    }),
            ),
          ],
        ),
      ],
    );
  }
}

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
