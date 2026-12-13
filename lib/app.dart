import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/ui/app_theme.dart';
import 'core/ui/day_change_watcher.dart';
import 'core/ui/main_shell.dart';
import 'core/db/database_provider.dart';
import 'core/ui/scaled_text.dart';
import 'core/ui/start_error_view.dart';
import 'features/ads/data/ad_service.dart';
import 'features/home_widget/ui/widget_launch_listener.dart';
import 'features/lock_screen/ui/lock_wallpaper_watcher.dart';
import 'features/onboarding/data/onboarding_service.dart';
import 'features/onboarding/ui/onboarding_art.dart';
import 'features/onboarding/ui/onboarding_screen.dart';
import 'features/settings/data/settings_service.dart';
import 'features/settings/domain/display_settings.dart';
import 'features/store/data/store_service.dart';
import 'features/todo/ui/todo_providers.dart';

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
      darkTheme: buildAppTheme(Brightness.dark),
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
  static const splashTime = Duration(milliseconds: 2000);

  /// 스플래시가 끝난 뒤 앱 오프닝 광고를 더 기다리는 최대 시간 (초기값).
  static const adWait = Duration(seconds: 3);

  @override
  ConsumerState<_StartGate> createState() => _StartGateState();
}

class _StartGateState extends ConsumerState<_StartGate> {
  bool _splashDone = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // 앱 오프닝 광고 (PRD 3.21): 스플래시 동안 불러 두고, 스플래시가 끝난 뒤 최대
    // [_StartGate.adWait]까지 기다려 불러졌으면 보여 준다. 더 늦으면 기다리지 않고 넘어간다.
    // 온보딩 전(처음 설치)과 광고 제거를 샀으면 띄우지 않는다.
    final adReady = _loadAppOpenAd();
    _timer = Timer(_StartGate.splashTime, () async {
      if (await adReady.timeout(_StartGate.adWait, onTimeout: () => false)) {
        await ref.read(adServiceProvider).showAppOpen();
      }
      if (mounted) setState(() => _splashDone = true);
    });
  }

  /// 앱 오프닝 광고를 불러 두면 true. 결제 뒤 앱이 꺼져 못 받은 포인트도 여기서 채운다 (PRD 3.20).
  Future<bool> _loadAppOpenAd() async {
    try {
      final store = ref.read(storeServiceProvider);
      if (await store.syncOnStart() > 0) ref.invalidate(balanceProvider);
      if (!await ref.read(onboardingDoneProvider.future)) return false;
      if (await store.adsRemoved()) return false;
      await ref.read(adServiceProvider).loadAppOpen();
      return true;
    } catch (e) {
      debugPrint('앱 오프닝 광고 준비 실패: ${e.runtimeType}');
      return false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = ref.watch(onboardingDoneProvider);
    // DB를 열지 못함 (업데이트 뒤 변환 실패 등). Riverpod은 실패한 Provider를 몇 번 다시
    // 시도하는 동안 '불러오는 중'으로 두므로, 첫 실패부터 안내 화면을 보여 준다.
    final error = done.error;
    final Widget page = error != null
        ? StartErrorView(
            key: const ValueKey('error'),
            error: error,
            // DB 연결을 새로 열고 다시 읽는다
            onRetry: () {
              ref.invalidate(appDatabaseProvider);
              ref.invalidate(onboardingDoneProvider);
            },
          )
        : !_splashDone
        ? const SplashView(key: ValueKey('splash'))
        : switch (done) {
            AsyncData(value: true) => const DayChangeWatcher(
              key: ValueKey('main'),
              child: WidgetLaunchListener(
                child: LockWallpaperWatcher(child: MainShell()),
              ),
            ),
            AsyncData(value: false) => const OnboardingScreen(
              key: ValueKey('onboarding'),
            ),
            // 스플래시 시간이 지나도 아직 불러오는 중이면 작은 로딩 표시
            _ => const SplashView(key: ValueKey('splash'), loading: true),
          };
    // 스플래시에서 다음 화면으로 갑자기 바뀌지 않게 부드럽게 겹쳐 바꾼다.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: page,
    );
  }
}
