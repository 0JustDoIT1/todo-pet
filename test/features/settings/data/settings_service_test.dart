import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/settings/data/settings_service.dart';
import 'package:todo_pet/features/settings/domain/display_settings.dart';

void main() {
  late AppDatabase db;
  late SettingsService settings;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    settings = SettingsService(db);
  });
  tearDown(() => db.close());

  test('처음에는 보통 글씨·휴대폰 따름 테마 (PRD 3.11)', () async {
    expect(await settings.watch().first, (
      textSize: TextSizeSetting.normal,
      theme: ThemeSetting.system,
    ));
  });

  test('바꾼 값이 저장되고 바로 다시 읽힌다', () async {
    await settings.setTextSize(TextSizeSetting.large);
    await settings.setTheme(ThemeSetting.dark);
    expect(await settings.watch().first, (
      textSize: TextSizeSetting.large,
      theme: ThemeSetting.dark,
    ));
  });

  test('글씨 크기는 작게·보통·크게 3가지, 보통은 배율 1', () {
    expect(TextSizeSetting.values.map((v) => v.label), ['작게', '보통', '크게']);
    expect(TextSizeSetting.normal.scale, 1.0);
    expect(
      TextSizeSetting.small.scale < 1 && TextSizeSetting.large.scale > 1,
      isTrue,
    );
  });
}
