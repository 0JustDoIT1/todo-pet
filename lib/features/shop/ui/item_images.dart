import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../home/ui/room_background.dart';

// 배경·소품·프리즈 도트 그림 (docs/ART_PROMPTS.md 5~7장). FilterQuality.none으로 그린다.

/// 배경 미리보기: 방 그림의 위쪽(벽과 바닥 경계)을 작은 카드로.
class BackgroundPreview extends StatelessWidget {
  const BackgroundPreview(this.backgroundId, {super.key, this.size = 64});

  final String backgroundId;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: context.palette.ink, width: 1.5),
    ),
    child: Image.asset(
      roomBackgroundAsset(backgroundId),
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.none,
    ),
  );
}

/// 소품 그림 (64×64 원본).
class PropImage extends StatelessWidget {
  const PropImage(this.itemId, {super.key, this.size = 56});

  final String itemId;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/props/$itemId.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.none,
  );
}

/// 프리즈 아이콘 (32×32 원본).
class FreezeIcon extends StatelessWidget {
  const FreezeIcon({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/items/freeze.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.none,
  );
}
