import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/lock_screen/domain/lock_wallpaper_rules.dart';

void main() {
  test('배경은 화면 폭을 꽉 채우는 정수배, 펫은 화면 폭 절반쯤 정수배로 바닥 쪽에', () {
    final l = LockWallpaperRules.layout(1080, 2280);
    // 256×5 = 1280 ≥ 1080, 양옆 100씩 잘림
    expect(l.backgroundScale, 5);
    expect(l.backgroundLeft, -100);
    // 1080×0.5/64 = 8.4 → 8배, 512px
    expect(l.petScale, 8);
    expect(l.petLeft, (1080 - 512) ~/ 2);
    expect(l.petTop + 512, (2280 * 0.8).round());
    expect(l.fadeHeight, (2280 * 0.45).round());
  });

  test('폭이 배경과 딱 맞으면 자르지 않는다', () {
    final l = LockWallpaperRules.layout(768, 1600);
    expect(l.backgroundScale, 3);
    expect(l.backgroundLeft, 0);
  });

  test('켜져 있을 때 처음 켰거나 그림 값이 바뀐 경우만 다시 적용', () {
    String key(String bg, {int stage = 2, String? skin}) =>
        LockWallpaperRules.key(
          backgroundId: bg,
          speciesId: 'cat',
          stage: stage,
          skinId: skin,
          width: 1080,
          height: 2280,
        );
    final k = key('bg_default');
    expect(
      LockWallpaperRules.needsApply(enabled: false, lastKey: null, key: k),
      isFalse,
    );
    expect(
      LockWallpaperRules.needsApply(enabled: true, lastKey: null, key: k),
      isTrue,
    );
    expect(
      LockWallpaperRules.needsApply(enabled: true, lastKey: k, key: k),
      isFalse,
    );
    expect(
      LockWallpaperRules.needsApply(
        enabled: true,
        lastKey: k,
        key: k,
        force: true,
      ),
      isTrue,
    );
    // 배경·단계·색상이 바뀌면 값도 바뀐다
    expect(key('bg_mint'), isNot(k));
    expect(key('bg_default', stage: 3), isNot(k));
    expect(key('bg_default', skin: 'cat_black'), isNot(k));
  });
}
