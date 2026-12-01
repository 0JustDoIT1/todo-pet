import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../home/ui/room_background.dart';

// 배경·소품·프리즈 도트 그림(docs/ART_PROMPTS.md)이 들어오기 전까지 쓰는 임시 그림.

/// 배경 미리보기: 벽·바닥 색을 작은 카드로.
class BackgroundPreview extends StatelessWidget {
  const BackgroundPreview(this.backgroundId, {super.key, this.size = 64});

  final String backgroundId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = roomPaletteFor(backgroundId);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Column(
        children: [
          Expanded(flex: 4, child: Container(color: palette.wall)),
          Expanded(flex: 6, child: Container(color: palette.floor)),
        ],
      ),
    );
  }
}

/// 소품 그림(임시 아이콘).
class PropImage extends StatelessWidget {
  const PropImage(this.itemId, {super.key, this.size = 56});

  final String itemId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (itemId) {
      'prop_cushion' => (Icons.bed, const Color(0xFFF08AA6)),
      'prop_plant' => (Icons.local_florist, const Color(0xFF5FA65A)),
      'prop_ball' => (Icons.sports_volleyball, const Color(0xFF7C8FE0)),
      'prop_lamp' => (Icons.light, const Color(0xFFE8B23A)),
      _ => (Icons.category, AppColors.inkSoft),
    };
    return SizedBox.square(
      dimension: size,
      child: Icon(icon, size: size * 0.9, color: color),
    );
  }
}

/// 프리즈 아이콘(임시).
class FreezeIcon extends StatelessWidget {
  const FreezeIcon({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.ac_unit, size: size * 0.9, color: const Color(0xFF4FA3D9));
}
