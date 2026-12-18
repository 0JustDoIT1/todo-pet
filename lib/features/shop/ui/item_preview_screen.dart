import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/point_pill.dart';
import '../../home/ui/decor_layer.dart';
import '../../home/ui/room_background.dart';
import '../../pet/domain/pet_expression_rules.dart';
import '../../pet/ui/pet_providers.dart';
import '../../pet/ui/pet_sprite.dart';
import '../data/item_service.dart';
import '../domain/shop_items.dart';
import '../../todo/ui/todo_providers.dart';
import 'shop_providers.dart';

/// 미리 보기 (PRD 3.8, Phase 3): 내 방에 이 배경을 끼우거나 소품을 놓은 모습.
/// 저장하지 않고, 닫으면 원래대로다. 아래에서 바로 살 수 있다.
class ItemPreviewScreen extends ConsumerWidget {
  const ItemPreviewScreen({super.key, required this.item});

  final ShopItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider).value ?? 0;
    final owned = (ref.watch(ownedItemsProvider).value ?? const []).any(
      (i) => i.itemId == item.id,
    );
    final equipped =
        ref.watch(equippedBackgroundProvider).value ?? defaultBackgroundId;
    final pet = ref.watch(activePetProvider).value;
    final isBackground = item.kind == ItemKind.background;

    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) => Stack(
                children: [
                  Positioned.fill(
                    child: RoomBackground(
                      backgroundId: isBackground ? item.id : equipped,
                    ),
                  ),
                  // 홈과 같은 바닥 영역에 놓인 소품 + 미리 보는 소품(가운데)
                  Positioned(
                    left: 8,
                    right: 8,
                    top: c.maxHeight * 0.38,
                    bottom: 0,
                    child: PlacedPropsLayer(
                      editing: false,
                      previewPropId: isBackground ? null : item.id,
                    ),
                  ),
                  if (pet != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: c.maxHeight * 0.12,
                      child: Center(
                        child: PetSprite(
                          speciesId: pet.pet.speciesId,
                          stage: pet.pet.stage,
                          skinId: pet.pet.skinId,
                          accessoryId: pet.pet.accessoryId,
                          cell: SpriteCell.happy,
                          size: PetExpressionRules.motion(pet.pet.stage).size,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                spacing: 12,
                children: [
                  PointPill(balance),
                  Expanded(
                    child: FilledButton(
                      onPressed: owned || balance < item.price
                          ? null
                          : () async {
                              await runItemAction(context, ref, () async {
                                await ref
                                    .read(itemServiceProvider)
                                    .buy(item.id);
                                return '${item.name} -${item.price}P';
                              });
                              if (context.mounted) Navigator.of(context).pop();
                            },
                      child: Text(
                        owned
                            ? '보유 중'
                            : balance < item.price
                            ? '${item.price - balance}P 모자라요'
                            : '${item.price}P로 사기',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      backgroundColor: context.palette.cream,
    );
  }
}
