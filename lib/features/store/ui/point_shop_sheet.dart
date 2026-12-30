import 'package:flutter/material.dart';

import '../../../core/ui/point_pill.dart';
import 'point_shop_tab.dart';

/// 포인트 칩 버튼 (PRD 3.20): 누르면 아래에서 포인트 묶음·광고 제거 창이 올라온다.
/// 홈·할일·상점 어디서 눌러도 같은 창이다.
class PointPillButton extends StatelessWidget {
  const PointPillButton(this.balance, {super.key, this.pillKey});

  final int balance;

  /// 칩 자리를 찾는 키 (홈의 '+NP'가 날아가는 곳).
  final Key? pillKey;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '포인트 충전',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showPointShop(context),
      child: PointPill(balance, key: pillKey, plus: true),
    ),
  );
}

/// 포인트 묶음·광고 제거 창.
Future<void> showPointShop(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  // 창 안에서 띄운 토스트가 창에 가려지지 않게 창만의 자리를 둔다.
  builder: (_) => const FractionallySizedBox(
    heightFactor: 0.62,
    child: ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: PointShopTab(),
      ),
    ),
  ),
);
