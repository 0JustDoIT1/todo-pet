/// 잠금화면 꾸미기 그림 배치 (PRD 3.19). 모든 값은 화면 픽셀.
class LockWallpaperLayout {
  const LockWallpaperLayout({
    required this.backgroundScale,
    required this.backgroundLeft,
    required this.petScale,
    required this.petLeft,
    required this.petTop,
    required this.fadeHeight,
  });

  /// 방 배경 배율(정수). 배경 폭이 화면 폭을 꽉 채우는 가장 작은 정수배, 위쪽 기준.
  final int backgroundScale;

  /// 배경 왼쪽 위치. 가운데 맞춤이라 넘치는 만큼 음수(양옆이 조금 잘림).
  final int backgroundLeft;

  /// 펫 '잠' 칸 배율(정수).
  final int petScale;
  final int petLeft;
  final int petTop;

  /// 위에서부터 진한 색을 옅어지게 덮는 높이 (시계가 잘 보이게).
  final int fadeHeight;
}

/// 잠금화면 꾸미기 규칙 (PRD 3.19).
abstract final class LockWallpaperRules {
  /// 방 배경 그림 크기 (docs/ART_PROMPTS.md 5장).
  static const backgroundWidth = 256;
  static const backgroundHeight = 512;

  /// 펫 시트 한 칸 크기.
  static const petCell = 64;

  /// 펫 폭이 화면 폭의 이 비율에 가깝게.
  static const petWidthRatio = 0.5;

  /// 펫 아래쪽 끝 위치 (화면 높이 비율). 아래 잠금 해제 안내보다 위.
  static const petBottomRatio = 0.8;

  /// 시계 자리를 덮는 높이 (화면 높이 비율).
  static const fadeRatio = 0.45;

  static LockWallpaperLayout layout(int width, int height) {
    final bgScale = (width / backgroundWidth).ceil().clamp(1, 1 << 20);
    final petScale = (width * petWidthRatio / petCell).round().clamp(
      1,
      1 << 20,
    );
    final petSize = petCell * petScale;
    return LockWallpaperLayout(
      backgroundScale: bgScale,
      backgroundLeft: ((width - backgroundWidth * bgScale) / 2).floor(),
      petScale: petScale,
      petLeft: ((width - petSize) / 2).floor(),
      petTop: (height * petBottomRatio).round() - petSize,
      fadeHeight: (height * fadeRatio).round(),
    );
  }

  /// 잠금화면 그림을 정하는 값. 이 값이 지난번과 같으면 다시 만들지 않는다.
  static String key({
    required String backgroundId,
    required String speciesId,
    required int stage,
    required String? skinId,
    String? accessoryId,
    required int width,
    required int height,
  }) => [
    backgroundId,
    speciesId,
    stage,
    skinId ?? '-',
    // 액세서리를 입었을 때만 붙인다 (Phase 5-4 전 키와 같게)
    ?accessoryId,
    '${width}x$height',
  ].join('|');

  /// 다시 적용할지. 켜져 있고, 처음 켰거나([force]) 그림을 정하는 값이 바뀌었을 때만.
  static bool needsApply({
    required bool enabled,
    required String? lastKey,
    required String key,
    bool force = false,
  }) => enabled && (force || lastKey != key);
}
