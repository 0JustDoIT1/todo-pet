import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/ui/app_theme.dart';
import 'core/ui/day_change_watcher.dart';
import 'core/ui/main_shell.dart';
import 'core/ui/scaled_text.dart';
import 'features/onboarding/data/onboarding_service.dart';
import 'features/onboarding/ui/onboarding_art.dart';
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
/// 켤 때는 앱 안 스플래시(시작 장면)를 잠깐 보여주고 넘어간다.
class _StartGate extends ConsumerStatefulWidget {
  const _StartGate();

  /// 앱 안 스플래시를 보여주는 최소 시간 (초기값).
  static const splashTime = Duration(milliseconds: 1200);

  @override
  ConsumerState<_StartGate> createState() => _StartGateState();
}

class _StartGateState extends ConsumerState<_StartGate> {
  bool _splashDone = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_StartGate.splashTime, () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = ref.watch(onboardingDoneProvider);
    if (!_splashDone && done is! AsyncError) return const SplashView();
    return switch (done) {
      AsyncData(value: true) => const DayChangeWatcher(child: MainShell()),
      AsyncData(value: false) => const OnboardingScreen(),
      AsyncError(:final error) => Scaffold(
        body: Center(child: Text('시작하지 못했어요: $error')),
      ),
      _ => const SplashView(),
    };
  }
}
