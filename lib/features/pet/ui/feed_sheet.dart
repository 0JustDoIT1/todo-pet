import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/point_pill.dart';
import '../domain/foods.dart';
import 'pet_sprite.dart';

/// 먹이 고르기 (기획서 5.8). 먹이 그림 칸을 누르면 그 먹이를 돌려준다.
/// 구매·급여는 호출하는 쪽에서 한다. 칸에는 그림과 가격만, 살 수 없으면 흐리게.
Future<FoodItem?> showFeedSheet(
  BuildContext context, {
  required int balance,
  required bool full,
  required int stage,
}) => showModalBottomSheet<FoodItem>(
  context: context,
  useSafeArea: true,
  builder: (context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Row(
            spacing: 8,
            children: [
              PointPill(balance),
              // 배가 부르면(배고픔 100) 먹이를 살 수 없다 (PRD 3.3)
              if (full) ...[
                Icon(Icons.no_meals_outlined, color: context.palette.inkSoft),
                Text(
                  '배불러요',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: context.palette.inkSoft,
                  ),
                ),
              ],
            ],
          ),
          Row(
            spacing: 10,
            children: [
              for (final f in foods)
                Expanded(
                  child: _FoodTile(
                    food: f,
                    stage: stage,
                    enabled: !full && balance >= f.price,
                    onTap: () => Navigator.pop(context, f),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  ),
);

class _FoodTile extends StatelessWidget {
  const _FoodTile({
    required this.food,
    required this.stage,
    required this.enabled,
    required this.onTap,
  });

  final FoodItem food;
  final int stage;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: '${food.nameFor(stage)} ${food.price}P',
    excludeSemantics: true,
    child: Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: context.palette.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: context.palette.line, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              spacing: 6,
              children: [
                FoodIcon(food, stage: stage, size: 56),
                Text(
                  '${food.price} P',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
