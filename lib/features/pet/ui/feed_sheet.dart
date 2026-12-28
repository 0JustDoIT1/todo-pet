import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../domain/foods.dart';
import 'pet_sprite.dart';

/// 돌보기 창에서 고른 것: 줄 먹이, 또는 0개인 칸을 눌러 상점으로 가기.
sealed class FeedChoice {
  const FeedChoice();
}

class FeedFood extends FeedChoice {
  const FeedFood(this.food);
  final FoodItem food;
}

class GoBuyFood extends FeedChoice {
  const GoBuyFood();
}

/// 먹이 주기 (PRD 3.5). 칸마다 먹이 그림과 가진 개수. 칸을 누르면 그 먹이를 돌려주고,
/// 0개인 칸은 흐리게 보이며 누르면 상점으로 가기를 돌려준다. 배가 부르면 '배불러요'이고
/// 가진 먹이도 줄 수 없다. 주기는 호출하는 쪽에서 한다.
Future<FeedChoice?> showFeedSheet(
  BuildContext context, {
  required Map<String, int> stock,
  required bool full,
  required int stage,
}) => showModalBottomSheet<FeedChoice>(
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
              const SheetTitle('먹이 주기'),
              const Spacer(),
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
                    count: stock[f.id] ?? 0,
                    full: full,
                    onTap: (stock[f.id] ?? 0) > 0
                        ? () => Navigator.pop(context, FeedFood(f))
                        : () => Navigator.pop(context, const GoBuyFood()),
                  ),
                ),
            ],
          ),
          // 가진 테마 먹이는 등급 먹이 뒤에 (PRD 3.31). 3개씩 한 줄.
          for (final row in _rows([
            for (final f in themeFoods)
              if ((stock[f.id] ?? 0) > 0) f,
          ]))
            Row(
              spacing: 10,
              children: [
                for (final f in row)
                  Expanded(
                    child: _FoodTile(
                      food: f,
                      stage: stage,
                      count: stock[f.id]!,
                      full: full,
                      onTap: () => Navigator.pop(context, FeedFood(f)),
                    ),
                  ),
                for (var i = row.length; i < 3; i++) const Spacer(),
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
    required this.count,
    required this.full,
    required this.onTap,
  });

  final FoodItem food;
  final int stage;
  final int count;
  final bool full;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final empty = count == 0;
    // 0개면 흐리게(누르면 상점으로), 배가 부르면 가진 먹이도 흐리게(줄 수 없음)
    final enabled = empty || !full;
    return Semantics(
      button: true,
      enabled: enabled,
      label: empty
          ? '${food.nameFor(stage)} 없음, 상점에서 사기'
          : '${food.nameFor(stage)} $count개',
      excludeSemantics: true,
      child: Opacity(
        opacity: empty || full ? 0.4 : 1,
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
                  FoodIcon(food, stage: stage, size: 64),
                  Text(
                    '×$count',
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
}

/// [items]를 3개씩 나눈다 (등급 먹이 줄과 같은 칸 폭).
List<List<FoodItem>> _rows(List<FoodItem> items) => [
  for (var i = 0; i < items.length; i += 3)
    items.sublist(i, i + 3 > items.length ? items.length : i + 3),
];
