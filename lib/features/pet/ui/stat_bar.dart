import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';

/// 기분·배고픔·애정도 게이지 한 줄 (홈 상태 카드·내 펫).
class StatBar extends StatelessWidget {
  const StatBar({
    super.key,
    this.icon,
    this.leading,
    required this.label,
    required this.value,
    required this.color,
    this.max = 100,
    this.caption,
  });

  final IconData? icon;

  /// [icon] 대신 앞에 둘 위젯 (내 펫 카드의 도트 감정 아이콘).
  final Widget? leading;
  final String label;
  final int value;
  final int max;
  final Color color;

  /// 막대 오른쪽 숫자. 없으면 막대만.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.labelLarge;
    return Row(
      spacing: 6,
      children: [
        leading ?? Icon(icon, size: 18, color: context.palette.ink),
        SizedBox(width: 42, child: Text(label, style: small)),
        Expanded(
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: context.palette.cream,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: context.palette.line, width: 1.5),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (value / max).clamp(0, 1).toDouble(),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ),
        if (caption != null) Text(caption!, style: small),
      ],
    );
  }
}
