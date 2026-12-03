import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/text/josa.dart';
import '../../../core/ui/app_theme.dart';
import '../../shop/data/item_service.dart';
import '../../shop/domain/shop_items.dart';
import '../../shop/ui/item_images.dart';
import '../../shop/ui/shop_providers.dart';

/// 방 바닥에 놓은 소품 (PRD 3.8). 위치는 영역 크기에 대한 비율로 저장한다.
/// [editing]이면 끌어서 옮길 수 있고, 손을 떼면 저장한다.
class PlacedPropsLayer extends ConsumerStatefulWidget {
  const PlacedPropsLayer({super.key, required this.editing});

  final bool editing;

  static const propSize = 72.0;

  @override
  ConsumerState<PlacedPropsLayer> createState() => _PlacedPropsLayerState();
}

class _PlacedPropsLayerState extends ConsumerState<PlacedPropsLayer> {
  /// 끄는 중인 소품의 임시 위치(비율).
  final _dragging = <String, Offset>{};

  @override
  Widget build(BuildContext context) {
    final placed = (ref.watch(ownedItemsProvider).value ?? const <OwnedItem>[])
        .where((i) => i.placedX != null && i.placedY != null);
    const size = PlacedPropsLayer.propSize;

    return LayoutBuilder(
      builder: (context, constraints) {
        final area = Size(
          (constraints.maxWidth - size).clamp(1, double.infinity).toDouble(),
          (constraints.maxHeight - size).clamp(1, double.infinity).toDouble(),
        );
        // 아래쪽(앞)에 있는 소품을 나중에 그려 위에 보이게 한다.
        final sorted = placed.toList()
          ..sort((a, b) => a.placedY!.compareTo(b.placedY!));
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final item in sorted)
              _prop(
                item,
                area,
                _dragging[item.itemId] ?? Offset(item.placedX!, item.placedY!),
              ),
          ],
        );
      },
    );
  }

  Widget _prop(OwnedItem item, Size area, Offset pos) {
    const size = PlacedPropsLayer.propSize;
    final image = PropImage(item.itemId, size: size);
    return Positioned(
      left: pos.dx * area.width,
      top: pos.dy * area.height,
      width: size,
      height: size,
      child: !widget.editing
          ? image
          : GestureDetector(
              onPanUpdate: (d) => setState(() {
                final p = _dragging[item.itemId] ?? pos;
                _dragging[item.itemId] = Offset(
                  (p.dx + d.delta.dx / area.width).clamp(0, 1),
                  (p.dy + d.delta.dy / area.height).clamp(0, 1),
                );
              }),
              onPanEnd: (_) async {
                final p = _dragging[item.itemId];
                if (p == null) return;
                await ref
                    .read(itemServiceProvider)
                    .placeProp(item.itemId, p.dx, p.dy);
                ref.invalidate(ownedItemsProvider);
                if (mounted) setState(() => _dragging.remove(item.itemId));
              },
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.palette.pink, width: 2),
                ),
                child: image,
              ),
            ),
    );
  }
}

/// 꾸미기 패널: 배경 바꾸기, 소품 놓기·치우기 (PRD 3.8).
class DecoratePanel extends ConsumerWidget {
  const DecoratePanel({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = ref.watch(ownedItemsProvider).value ?? const <OwnedItem>[];
    final equipped =
        ref.watch(equippedBackgroundProvider).value ?? defaultBackgroundId;
    final backgrounds = [
      defaultBackgroundId,
      for (final i in owned)
        if (i.kind == ItemKind.background) i.itemId,
    ];
    final props = owned.where((i) => i.kind == ItemKind.prop).toList();
    final textTheme = Theme.of(context).textTheme;
    final service = ref.read(itemServiceProvider);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: context.palette.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.palette.ink, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Text('꾸미기', style: textTheme.titleLarge),
              const Spacer(),
              Text(
                '소품은 끌어서 옮겨요',
                style: textTheme.bodySmall?.copyWith(
                  color: context.palette.inkSoft,
                ),
              ),
            ],
          ),
          Text('배경', style: textTheme.titleSmall),
          SizedBox(
            height: 64,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final id in backgrounds)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => runItemAction(context, ref, () async {
                        final fan = await service.equipBackground(id);
                        // 처음 좋아하는 방을 알게 되면 알려준다 (PRD 3.12).
                        return fan == null
                            ? null
                            : '${Josa.topic(fan)} 이 방을 정말 좋아해요!';
                      }),
                      child: Opacity(
                        opacity: id == equipped ? 1 : 0.55,
                        child: Column(
                          children: [
                            BackgroundPreview(id, size: 40),
                            Text(
                              id == defaultBackgroundId
                                  ? '기본 방'
                                  : shopItemById(id)?.name ?? id,
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text('소품', style: textTheme.titleSmall),
          if (props.isEmpty)
            Text('상점 소품 탭에서 소품을 사면 여기서 놓을 수 있어요', style: textTheme.bodySmall)
          else
            SizedBox(
              height: 72,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in props)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Column(
                        children: [
                          PropImage(p.itemId, size: 36),
                          SizedBox(
                            height: 28,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                minimumSize: Size.zero,
                              ),
                              onPressed: () =>
                                  runItemAction(context, ref, () async {
                                    p.placedX == null
                                        ? await service.placeProp(
                                            p.itemId,
                                            0.5,
                                            0.5,
                                          )
                                        : await service.removeProp(p.itemId);
                                    return null;
                                  }),
                              child: Text(p.placedX == null ? '놓기' : '치우기'),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          FilledButton(onPressed: onDone, child: const Text('완료')),
        ],
      ),
    );
  }
}
