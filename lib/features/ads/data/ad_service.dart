import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// 광고 (PRD 3.21): 앱을 켤 때 앱 오프닝 광고 1번, 할일·상점·설정 탭 아래 배너.
/// 광고 단위 id는 `--dart-define=ADMOB_APP_OPEN_ID=...`, `ADMOB_BANNER_ID=...`로 넘긴다.
/// 없으면 Google 테스트 광고 단위를 쓴다(출시 전에 실제 id로 바꾼다).
abstract final class AdUnits {
  static const appOpen = String.fromEnvironment(
    'ADMOB_APP_OPEN_ID',
    defaultValue: 'ca-app-pub-3940256099942544/9257395921',
  );
  static const banner = String.fromEnvironment(
    'ADMOB_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/9214589741',
  );
}

/// 광고 SDK 준비와 앱 오프닝 광고. 휴대폰(Android)이 아니면(테스트 등) 아무것도 하지 않는다.
class AdService {
  Future<bool>? _ready;
  AppOpenAd? _appOpen;

  static bool get _supported => !kIsWeb && Platform.isAndroid;

  /// 개인정보 동의(UMP, 필요한 지역에서만 창이 뜬다)를 받고 광고 SDK를 준비한다.
  /// 광고를 요청해도 되면 true.
  Future<bool> init() => _ready ??= () async {
    if (!_supported) return false;
    try {
      final consent = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => ConsentForm.loadAndShowConsentFormIfRequired(
          (_) => consent.complete(),
        ),
        (_) => consent.complete(),
      );
      await consent.future;
      if (!await ConsentInformation.instance.canRequestAds()) return false;
      await MobileAds.instance.initialize();
      return true;
    } catch (e) {
      debugPrint('광고 준비 실패: ${e.runtimeType}');
      return false;
    }
  }();

  /// 앱 오프닝 광고를 미리 불러 둔다. 스플래시가 끝날 때 [showAppOpen]으로 보여 준다.
  Future<void> loadAppOpen() async {
    if (!await init()) return;
    final loaded = Completer<void>();
    await AppOpenAd.load(
      adUnitId: AdUnits.appOpen,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpen = ad;
          loaded.complete();
        },
        onAdFailedToLoad: (e) {
          debugPrint('앱 오프닝 광고 불러오기 실패: ${e.code}');
          loaded.complete();
        },
      ),
    );
    await loaded.future;
  }

  /// 불러 둔 앱 오프닝 광고가 있으면 보여 주고, 닫힐 때 끝난다. 없으면 바로 끝난다.
  Future<void> showAppOpen() async {
    final ad = _appOpen;
    _appOpen = null;
    if (ad == null) return;
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        closed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        closed.complete();
      },
    );
    await ad.show();
    await closed.future;
  }
}

final adServiceProvider = Provider((ref) => AdService());
