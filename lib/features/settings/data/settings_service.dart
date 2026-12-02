import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../domain/display_settings.dart';

/// 화면 설정 (PRD 3.11): 글씨 크기·테마.
typedef DisplaySettings = ({TextSizeSetting textSize, ThemeSetting theme});

/// 화면 설정 읽기·저장. 값은 user_profile 한 줄에 있다.
class SettingsService {
  SettingsService(this._db);

  final AppDatabase _db;

  /// 설정이 바뀔 때마다 새 값을 보낸다(앱 전체에 바로 적용).
  Stream<DisplaySettings> watch() => _db
      .select(_db.userProfile)
      .watchSingle()
      .map((p) => (textSize: p.textSize, theme: p.themeMode));

  Future<void> setTextSize(TextSizeSetting value) => _db
      .update(_db.userProfile)
      .write(UserProfileCompanion(textSize: Value(value)));

  Future<void> setTheme(ThemeSetting value) => _db
      .update(_db.userProfile)
      .write(UserProfileCompanion(themeMode: Value(value)));
}

final settingsServiceProvider = Provider<SettingsService>(
  (ref) => SettingsService(ref.watch(appDatabaseProvider)),
);

final displaySettingsProvider = StreamProvider<DisplaySettings>(
  (ref) => ref.watch(settingsServiceProvider).watch(),
);
