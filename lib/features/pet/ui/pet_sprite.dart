import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../shop/domain/pet_wear.dart';
import '../domain/accessory_anchors.dart';
import '../domain/foods.dart';
import '../domain/pet_expression_rules.dart';
import '../domain/pet_skins.dart';

/// 펫 시트의 칸 (PRD 3.5): 기본 | 눈 감음 | 기쁨 | 배고픔 | 걷기1 | 걷기2 | 우울 | 먹기.
enum SpriteCell { neutral, blink, happy, hungry, walk1, walk2, sad, eat }

/// 그림이 있는 마지막 단계. 더 높은 단계는 이 단계 그림을 쓴다 (PRD 3.5).
const petArtMaxStage = 3;

/// 시트에 우울 칸(7번째)이 있는지. 없으면 우울 칸 대신 기본 칸을 보여준다.
const petSheetHasSad = true;

/// 펫 시트의 칸 수 (표정 4 + 걷기 2 + 우울 1 + 먹기 1, docs/ART_PROMPTS.md 14장 12칸 원본에서 자름).
const petSheetCells = 8;

/// 펫 그림이 바라보는 방향. 지금 그림은 몸이 보는 사람 기준 왼쪽으로 돌아 있다
/// (docs/ART_PROMPTS.md 1장). 오른쪽으로 갈 때 좌우 반전한다.
const petArtFacesLeft = true;

/// 모션 시트의 칸 (PRD 3.18, docs/ART_PROMPTS.md 12장): 잠 | 기지개 | 점프 | 고유 칸.
enum MoveCell { sleep, stretch, jump, special }

/// 모션 시트(`stage<N>_moves.png`)가 있는 계열. 1~3단계와 색상까지 모두 있어야 넣는다.
const petMoveArtSpecies = {
  'cat',
  'dog',
  'rabbit',
  'hamster',
  'penguin',
  'fox',
  'chick',
  'bear',
  'hedgehog',
};

/// 펫 시트 파일 경로. 단계는 그림이 있는 단계로 맞추고, [skinId]가 이 계열 색상이면 그 색 시트.
String petSheetPath({
  required String speciesId,
  required int stage,
  String? skinId,
}) => _sheetPath(speciesId, stage, skinId, '');

/// 모션 시트 파일 경로 `stage<N>_moves[_색].png`. 단계·색상은 [petSheetPath]와 같은 규칙.
String petMovesSheetPath({
  required String speciesId,
  required int stage,
  String? skinId,
}) => _sheetPath(speciesId, stage, skinId, '_moves');

String _sheetPath(String speciesId, int stage, String? skinId, String kind) {
  final s = stage.clamp(1, petArtMaxStage);
  final skin = skinById(skinId);
  final suffix = skin != null && skin.speciesId == speciesId
      ? '_${skin.variant}'
      : '';
  return 'assets/pets/$speciesId/stage$s$kind$suffix.png';
}

/// 펫 시트(1행)에서 한 칸만 보여준다. 픽셀이 흐려지지 않게 FilterQuality.none.
/// [silhouette]이면 검은 그림자로 보여준다(펫 고르기의 3단계 미리보기).
class PetSprite extends StatelessWidget {
  const PetSprite({
    super.key,
    required this.speciesId,
    required this.stage,
    this.cell = SpriteCell.neutral,
    this.size = 64,
    this.silhouette = false,
    this.skinId,
    this.moveCell,
    this.accessoryId,
  });

  /// 입은 액세서리 (PRD 3.27). 칸마다 머리 위·목 자리(`accessoryAnchors`)에 겹쳐 그린다.
  /// 실루엣이면 그리지 않는다.
  final String? accessoryId;

  final String speciesId;

  /// 모션 시트 칸. 있으면 [cell] 대신 이 칸을 보여준다(모션 시트가 있는 계열만, 아니면 [cell]).
  final MoveCell? moveCell;

  /// 입은 색상 (PRD 3.8). null이거나 이 계열 색상이 아니면 기본색.
  final String? skinId;
  final int stage;
  final SpriteCell cell;
  final double size;
  final bool silhouette;

  @override
  Widget build(BuildContext context) {
    final move = moveCell;
    Widget image = move != null && petMoveArtSpecies.contains(speciesId)
        ? SheetCell(
            petMovesSheetPath(
              speciesId: speciesId,
              stage: stage,
              skinId: skinId,
            ),
            cells: MoveCell.values.length,
            index: move.index,
            size: size,
          )
        : SheetCell(
            petSheetPath(speciesId: speciesId, stage: stage, skinId: skinId),
            cells: petSheetCells,
            index: cell == SpriteCell.sad && !petSheetHasSad
                ? SpriteCell.neutral.index
                : cell.index,
            size: size,
          );
    final acc = accessoryById(accessoryId);
    if (acc != null && !silhouette && accessoryArtReady.contains(acc.id)) {
      final useMove = move != null && petMoveArtSpecies.contains(speciesId);
      final overlay = _accessoryOverlay(
        acc,
        useMove ? petSheetCells + move.index : cell.index,
      );
      if (overlay != null) {
        image = SizedBox.square(
          dimension: size,
          child: Stack(clipBehavior: Clip.none, children: [image, overlay]),
        );
      }
    }
    if (silhouette) {
      image = ColorFiltered(
        // 실루엣은 그림의 일부라 테마와 상관없이 진한 갈색
        colorFilter: ColorFilter.mode(AppPalette.light.ink, BlendMode.srcIn),
        child: image,
      );
    }
    return image;
  }
}

extension on PetSprite {
  /// 액세서리를 칸의 머리 위(아래 끝 25%가 머리에 묻히게)나 목(그림 위 30%가 목 줄에 오게)에 둔다.
  Widget? _accessoryOverlay(PetAccessory acc, int index) {
    final cells = accessoryAnchors[speciesId]?[stage.clamp(1, petArtMaxStage)];
    if (cells == null || index >= cells.length) return null;
    final a = cells[index];
    final head = acc.slot == AccessorySlot.head;
    final base = head ? a.hw : a.nw;
    if (base <= 0) return null;
    final k = size / 64;
    final width = base * acc.scale * k;
    return Positioned(
      left: (head ? a.hx : a.nx) * k - width / 2,
      top: (head ? a.hy : a.ny) * k,
      width: width,
      child: FractionalTranslation(
        translation: Offset(0, head ? -0.75 : -0.3),
        child: Image.asset(
          acc.asset,
          width: width,
          fit: BoxFit.fitWidth,
          filterQuality: FilterQuality.none,
        ),
      ),
    );
  }
}

/// 그림이 있는 먹이 메뉴 단계. 2단계는 `<등급>.png`, 1·3단계는 `<등급>_s1.png`·`<등급>_s3.png`.
const foodArtStages = {1, 2, 3};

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
    fit: BoxFit.contain,
    filterQuality: FilterQuality.none,
  );
}

/// 감정 아이콘. 도트 시트(`assets/emotes/emotes.png`, 1행 8칸)에서 한 칸을 보여준다.
/// 칸 순서는 [Emote] 순서와 같다 (docs/ART_PROMPTS.md 1장).
class EmoteIcon extends StatelessWidget {
  const EmoteIcon(this.emote, {super.key, this.size = 36});

  final Emote emote;
  final double size;

  @override
  Widget build(BuildContext context) => SheetCell(
    'assets/emotes/emotes.png',
    cells: Emote.values.length,
    index: emote.index,
    size: size,
  );
}

/// 가로 1행 시트에서 [index]번째 정사각형 칸만 [size] 크기로 보여준다.
/// 픽셀이 흐려지지 않게 FilterQuality.none.
class SheetCell extends StatelessWidget {
  const SheetCell(
    this.asset, {
    super.key,
    required this.cells,
    required this.index,
    required this.size,
  });

  final String asset;
  final int cells;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipRect(
      child: OverflowBox(
        maxWidth: size * cells,
        maxHeight: size,
        // 칸 i → 정렬 x = -1 + i × 2 / (칸 수 - 1)
        alignment: Alignment(-1 + index * 2 / (cells - 1), 0),
        child: Image.asset(
          asset,
          width: size * cells,
          height: size,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none,
        ),
      ),
    ),
  );
}
