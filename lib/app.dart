import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/ui/app_theme.dart';
import 'core/ui/day_change_watcher.dart';
import 'core/ui/main_shell.dart';
import 'core/ui/scaled_text.dart';
import 'features/onboarding/data/onboarding_service.dart';
import 'features/onboarding/ui/onboarding_screen.dart';
import 'features/settings/data/settings_service.dart';
import 'features/settings/domain/display_settings.dart';

class TodoPetApp extends ConsumerWidget {
  const TodoPetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 화면 설정(PRD 3.11). 읽는 동안은 기본값(보통·휴대폰 따름).
    final settings = ref.watch(displaySettingsProvider).value;
    final textSize = settings?.textSize ?? TextSizeSetting.normal;
    return MaterialApp(
      title: '투두펫',
      theme: buildAppTheme(),
      themeMode: switch (settings?.theme ?? ThemeSetting.system) {
        ThemeSetting.system => ThemeMode.system,
        ThemeSetting.light => ThemeMode.light,
        ThemeSetting.dark => ThemeMode.dark,
      },
      locale: const Locale('ko'),
      supportedLocales: const [Locale('ko')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) =>
          AppTextScale(factor: textSize.scale, child: child!),
      home: const _StartGate(),
    );
  }
}

/// 온보딩을 마치지 않았으면 온보딩, 마쳤으면 하단 탭 화면.
class _StartGate extends ConsumerWidget {
  const _StartGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(onboardingDoneProvider)) {
      AsyncData(value: true) => const DayChangeWatcher(child: MainShell()),
      AsyncData(value: false) => const OnboardingScreen(),
      AsyncError(:final error) => Scaffold(
        body: Center(child: Text('시작하지 못했어요: $error')),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}
