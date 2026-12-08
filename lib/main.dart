import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/account/data/cloud_backup_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 앱에 넣은 글꼴(Jua, OFL)의 라이선스를 라이선스 화면에 보여준다.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Jua (글꼴)'], text);
  });
  runApp(
    ProviderScope(
      overrides: [
        cloudAvailableProvider.overrideWithValue(await _initFirebase()),
      ],
      child: const TodoPetApp(),
    ),
  );
}

/// Firebase를 준비한다 (PRD 3.17). 설정 파일이 없거나 실패하면 false: 앱은 로컬로만 쓴다.
Future<bool> _initFirebase() async {
  try {
    await Firebase.initializeApp();
    return true;
  } catch (e) {
    debugPrint('Firebase 준비 실패: ${e.runtimeType}');
    return false;
  }
}
