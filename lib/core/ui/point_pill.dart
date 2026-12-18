import 'package:flutter/material.dart';

import 'app_theme.dart';

/// 포인트 잔액 알약 (동전 + "125 P"). [plus]면 끝에 작은 '+'를 붙여 누를 수 있다는 걸 알린다.
class PointPill extends StatelessWidget {
  const PointPill(this.balance, {super.key, this.plus = false});

  final int balance;
  final bool plus;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium;
    return Container(
      padding: EdgeInsets.fromLTRB(4, 4, plus ? 4 : 14, 4),
      decoration: BoxDecoration(
        color: context.palette.butter,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: context.palette.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.palette.coin,
              shape: BoxShape.circle,
              border: Border.all(color: context.palette.ink, width: 1.5),
            ),
            child: Text(
              'P',
              style: style?.copyWith(fontSize: 14, color: context.palette.ink),
            ),
          ),
          Text('$balance P', style: style),
          if (plus)
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.palette.pink,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, size: 16, color: Colors.white),
            ),
        ],
      ),
    );
  }
}
