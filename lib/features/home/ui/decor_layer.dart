import 'dart:math' as math;

import '../../pet/domain/prop_play_rules.dart';
import '../../shop/domain/prop_scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/text/josa.dart';
import '../../../core/ui/app_theme.dart';
import '../../shop/data/item_service.dart';
import '../../shop/domain/shop_items.dart';
import '../../shop/ui/item_images.dart';
import '../../shop/ui/shop_providers.dart';

/// 펫이 지금 함께 노는 소품 (PRD 3.32). [seq]가 바뀔 때마다 소품이 한 번 움직인다.
class PropPlay extends Notifier<({String id, int seq})?> {
  @override
  ({String id, int seq})? build() => null;

  void play(String id) => state = (id: id, seq: (state?.seq ?? 0) + 1);
}

final propPlayProvider = NotifierProvider<PropPlay, ({String id, int seq})?>(
  PropPlay.new,
);

/// 방 바닥에 놓은 소품 (PRD 3.8). 위치는 영역 크기에 대한 비율로 저장한다.
/// [editing]이면 소품을 눌러 고르고([onSelect]), 고른 소품([selectedId])만
/// 끌어서 옮길 수 있다(손을 떼면 저장). 고르는 동안 다른 소품은 흐리게 보인다.
class PlacedPropsLayer extends ConsumerStatefulWidget {
  const PlacedPropsLayer({
    super.key,
    required this.editing,
    this.selectedId,
    this.onSelect,
    this.previewPropId,
  });

  final bool editing;

  /// 상점 미리 보기: 이 소품을 가운데에 놓은 것처럼 보여준다(저장하지 않음, PRD 3.8).
  final String? previewPropId;
  final String? selectedId;
  final ValueChanged<String>? onSelect;

  static const propSize = 72.0;

  @override
  ConsumerState<PlacedPropsLayer> createState() => _PlacedPropsLayerState();
}

/// 소품 크기 배율을 그림 바닥 가운데 기준으로 적용한다 (칸 자리·저장 위치는 그대로).
Widget _scaled(String propId, Widget image) {
  final k = propScale(propId);
  if (k == 1.0) return image;
  return Transform.scale(
    scale: k,
    alignment: Alignment.bottomCenter,
    child: image,
  );
}

class _PlacedPropsLayerState extends ConsumerState<PlacedPropsLayer> {
  /// 끄는 중인 소품의 임시 위치(비율).
  final _dragging = <String, Offset>{};

  @override
  Widget build(BuildContext context) {
    final placed = (ref.watch(ownedItemsProvider).value ?? const <OwnedItem>[])
        .where((i) => i.placedX != null && i.placedY != null);
    final play = ref.watch(propPlayProvider);
    const size = PlacedPropsLayer.propSize;

    return LayoutBuilder(
      builder: (context, constraints) {
        final area = Size(
          (constraints.maxWidth - size).clamp(1, double.infinity).toDouble(),
          (constraints.maxHeight - size).clamp(1, double.infinity).toDouble(),
        );
        // 아래쪽(앞)에 있는 소품을 나중에 그려 위에 보이게 한다. 고른 소품은 맨 위.
        final sorted = placed.toList()
          ..sort((a, b) => a.placedY!.compareTo(b.placedY!));
        final selected = sorted.where((i) => i.itemId == widget.selectedId);
        final preview = widget.previewPropId;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final item in [
              ...sorted.where((i) => i.itemId != widget.selectedId),
              ...selected,
            ])
              _prop(
                item,
                area,
                _dragging[item.itemId] ?? Offset(item.placedX!, item.placedY!),
                playSeq: play?.id == item.itemId ? play!.seq : null,
              ),
            if (preview != null && !sorted.any((i) => i.itemId == preview))
              Positioned(
                left: 0.5 * area.width,
                top: 0.5 * area.height,
                width: size,
                height: size,
                child: _scaled(preview, PropImage(preview, size: size)),
              ),
          ],
        );
      },
    );
  }

  Widget _prop(OwnedItem item, Size area, Offset pos, {int? playSeq}) {
    const size = PlacedPropsLayer.propSize;
    var image = _scaled(item.itemId, PropImage(item.itemId, size: size));
    final motion = PropPlayRules.motionFor(item.itemId);
    if (motion != null && playSeq != null && !widget.editing) {
      image = _PropMotion(
        key: ValueKey('${item.itemId}#$playSeq'),
        motion: motion,
        child: image,
      );
    }
    final selectedId = widget.selectedId;
    final Widget child;
    if (!widget.editing) {
      child = image;
    } else if (selectedId == null) {
      // 고르기: 눌러서 옮길 소품을 고른다.
      child = GestureDetector(
        onTap: () => widget.onSelect?.call(item.itemId),
        child: image,
      );
    } else if (selectedId != item.itemId) {
      child = IgnorePointer(child: Opacity(opacity: 0.4, child: image));
    } else {
      child = GestureDetector(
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
            border: Border.all(color: context.palette.pink, width: 3),
          ),
          child: image,
        ),
      );
    }
    return Positioned(
      left: pos.dx * area.width,
      top: pos.dy * area.height,
      width: size,
      height: size,
      child: child,
    );
  }
}

/// 꾸미기 패널: 배경 바꾸기, 소품 놓기·치우기 (PRD 3.8).
class DecoratePanel extends ConsumerWidget {
  const DecoratePanel({
    super.key,
    required this.onDone,
    required this.onSelectProp,
  });

  final VoidCallback onDone;

  /// 소품 칸을 눌렀을 때 (홈이 패널을 숨기고 그 소품만 옮기게 한다).
  final ValueChanged<String> onSelectProp;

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
          Text('꾸미기', style: textTheme.titleLarge),
          Text('배경', style: textTheme.titleSmall),
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                // 누르면 장착. 장착한 배경은 분홍 테두리.
                for (final id in backgrounds)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _ItemTile(
                      label: backgroundName(id) ?? id,
                      selected: id == equipped,
                      onTap: () => runItemAction(context, ref, () async {
                        final fan = await service.equipBackground(id);
                        // 처음 좋아하는 방을 알게 되면 알려준다 (PRD 3.12).
                        return fan == null
                            ? null
                            : '${Josa.topic(fan)} 이 방을 정말 좋아해요!';
                      }),
                      child: BackgroundPreview(id, size: 44),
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
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  // 누르면 (안 놓았으면 가운데에 놓고) 그 소품을 옮기러 간다.
                  // 놓은 소품은 분홍 테두리.
                  for (final p in props)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _ItemTile(
                        label: shopItemById(p.itemId)?.name ?? p.itemId,
                        selected: p.placedX != null,
                        onTap: p.placedX != null
                            ? () => onSelectProp(p.itemId)
                            : () => runItemAction(context, ref, () async {
                                await service.placeProp(p.itemId, 0.5, 0.5);
                                onSelectProp(p.itemId);
                                return null;
                              }),
                        child: PropImage(p.itemId, size: 40),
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

/// 꾸미기 패널의 배경·소품 한 칸. 고른(장착·놓은) 것은 분홍 테두리와 옅은 분홍 바탕.
class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  /// 화면 읽기용 이름 (화면에는 글씨를 쓰지 않는다).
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
    child: Material(
      color: selected ? context.palette.pinkSoft : context.palette.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? context.palette.pink : context.palette.line,
          width: selected ? 3 : 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox.square(dimension: 56, child: Center(child: child)),
      ),
    ),
  );
}

/// 펫이 놀 때 소품이 한 번 움직인다 (PRD 3.32): 굴러갔다 돌아오기·좌우 흔들기.
class _PropMotion extends StatefulWidget {
  const _PropMotion({super.key, required this.motion, required this.child});

  final PropMotion motion;
  final Widget child;

  @override
  State<_PropMotion> createState() => _PropMotionState();
}

class _PropMotionState extends State<_PropMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _ctl,
    child: widget.child,
    builder: (context, child) {
      final t = _ctl.value;
      // 처음과 끝은 제자리(0), 가운데에서 크게.
      final env = math.sin(t * math.pi);
      switch (widget.motion) {
        case PropMotion.roll:
          final dx = math.sin(t * math.pi * 2) * 14 * env;
          return Transform.translate(
            offset: Offset(dx, 0),
            child: Transform.rotate(angle: dx / 14 * math.pi / 2, child: child),
          );
        case PropMotion.wobble:
          return Transform.rotate(
            angle: math.sin(t * math.pi * 8) * 0.08 * env,
            alignment: Alignment.bottomCenter,
            child: child,
          );
      }
    },
  );
}
