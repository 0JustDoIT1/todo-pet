import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../domain/foods.dart';
import '../domain/pet_expression_rules.dart';

/// 펫 시트의 칸 (PRD 3.5): 기본 | 눈 감음 | 기쁨 | 배고픔 | 걷기1 | 걷기2.
enum SpriteCell { neutral, blink, happy, hungry, walk1, walk2 }

/// 그림이 있는 마지막 단계. 더 높은 단계는 이 단계 그림을 쓴다 (PRD 3.5).
/// 3단계 그림을 넣으면 3으로 바꾼다.
const petArtMaxStage = 2;

/// 지금 들어 있는 펫 시트의 칸 수. 예전 그림은 4칸(걷기 없음),
/// v0.9 그림(표정 4 + 걷기 2)을 넣으면 6으로 바꾼다.
const petSheetCells = 4;

/// 펫 시트(1행)에서 한 칸만 보여준다. 픽셀이 흐려지지 않게 FilterQuality.none.
/// 시트에 없는 칸(4칸 시트의 걷기)은 기본 칸으로 보여준다.
/// [silhouette]이면 검은 그림자로 보여준다(펫 고르기의 3단계 미리보기).
class PetSprite extends StatelessWidget {
  const PetSprite({
    super.key,
    required this.speciesId,
    required this.stage,
    this.cell = SpriteCell.neutral,
    this.size = 64,
    this.silhouette = false,
  });

  final String speciesId;
  final int stage;
  final SpriteCell cell;
  final double size;
  final bool silhouette;

  @override
  Widget build(BuildContext context) {
    final s = stage.clamp(1, petArtMaxStage);
    final index = cell.index < petSheetCells ? cell.index : 0;
    Widget image = SizedBox.square(
      dimension: size,
      child: ClipRect(
        child: OverflowBox(
          maxWidth: size * petSheetCells,
          maxHeight: size,
          // 칸 i → 정렬 x = -1 + i × 2 / (칸 수 - 1)
          alignment: Alignment(-1 + index * 2 / (petSheetCells - 1), 0),
          child: Image.asset(
            'assets/pets/$speciesId/stage$s.png',
            width: size * petSheetCells,
            height: size,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
          ),
        ),
      ),
    );
    if (silhouette) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.mode(AppColors.ink, BlendMode.srcIn),
        child: image,
      );
    }
    return image;
  }
}

/// 그림이 있는 먹이 메뉴 단계. 1·3단계 그림(`<등급>_s1.png`·`<등급>_s3.png`)을 넣으면 추가한다.
const foodArtStages = {2};

/// 먹이 아이콘 (32×32 원본을 확대). [stage] 단계 메뉴 그림, 없으면 2단계 그림.
class FoodIcon extends StatelessWidget {
  const FoodIcon(this.food, {super.key, required this.stage, this.size = 40});

  final FoodItem food;
  final int stage;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    switch (stage.clamp(1, 3)) {
      final s when s != 2 && foodArtStages.contains(s) =>
        'assets/food/${food.id}_s$s.png',
      _ => 'assets/food/${food.id}.png',
    },
    width: size,
    height: size,
    filterQuality: FilterQuality.none,
  );
}

/// 감정 아이콘. 도트 시트(`assets/emotes/emotes.png`)가 들어오기 전까지
/// Material 아이콘으로 임시 표시한다.
class EmoteIcon extends StatelessWidget {
  const EmoteIcon(this.emote, {super.key, this.size = 36});

  final Emote emote;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (emote) {
      Emote.heart => (Icons.favorite, const Color(0xFFE85A6B)),
      Emote.note => (Icons.music_note, const Color(0xFF7C6FD6)),
      Emote.food => (Icons.rice_bowl, const Color(0xFFE39B3A)),
      Emote.sleep => (Icons.bedtime, const Color(0xFF5B7FC7)),
      Emote.exclaim => (Icons.priority_high, const Color(0xFFE0533D)),
      Emote.question => (Icons.question_mark, const Color(0xFF4F9C8A)),
      Emote.sparkle => (Icons.auto_awesome, const Color(0xFFF2B233)),
      Emote.bigHeart => (Icons.favorite, const Color(0xFFFF4F8B)),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.paper,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Icon(
        icon,
        color: color,
        size: size * (emote == Emote.bigHeart ? 0.72 : 0.58),
      ),
    );
  }
}
