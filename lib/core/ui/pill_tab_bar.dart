import 'package:flutter/material.dart';

import 'app_theme.dart';

/// 둥근 테두리 안에 탭을 나란히 두고, 선택한 탭을 분홍 알약으로 채운다.
/// AppBar.bottom에도 넣을 수 있다. 탭 모양은 테마의 tabBarTheme.
class PillTabBar extends StatelessWidget implements PreferredSizeWidget {
  const PillTabBar({super.key, required this.labels});

  final List<String> labels;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.palette.paper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.palette.line, width: 1.5),
      ),
      // 글씨를 크게 해도 탭 글자가 잘리지 않게, 칸보다 길면 줄여서 보여준다.
      child: TabBar(
        tabs: [
          for (final l in labels)
            Tab(
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(l)),
            ),
        ],
      ),
    ),
  );
}
