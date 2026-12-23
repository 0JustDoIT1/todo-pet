import 'package:flutter/material.dart';

import '../domain/species.dart';

/// 계열 발자국 그림 경로 (docs/ART_PROMPTS.md 18장, 16×16 한 색). 모르는 계열은 고양이 것.
String pawAsset(String speciesId) => allSpecies.any((s) => s.id == speciesId)
    ? 'assets/paws/$speciesId.png'
    : 'assets/paws/cat.png';

/// [speciesId] 펫의 발자국을 [color]로 칠해 [size] 정사각형 안에 그린다
/// (일기 카드 도장·화폐 발자국 아이콘·무지개 발자국).
class PawPrint extends StatelessWidget {
  const PawPrint({
    super.key,
    required this.speciesId,
    required this.color,
    this.size = 26,
  });

  final String speciesId;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    pawAsset(speciesId),
    width: size,
    height: size,
    color: color,
    colorBlendMode: BlendMode.srcIn,
    filterQuality: FilterQuality.none,
  );
}
