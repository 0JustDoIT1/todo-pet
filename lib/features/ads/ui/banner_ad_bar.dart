import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../store/data/store_service.dart';
import '../data/ad_service.dart';

/// 화면 맨 아래 배너 광고 (PRD 3.21). 광고 제거를 샀거나 광고를 불러오지 못하면 자리를 차지하지 않는다.
class BannerAdBar extends ConsumerStatefulWidget {
  const BannerAdBar({super.key});

  @override
  ConsumerState<BannerAdBar> createState() => _BannerAdBarState();
}

class _BannerAdBarState extends ConsumerState<BannerAdBar> {
  BannerAd? _ad;
  bool _loading = false;

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  Future<void> _load(int width) async {
    if (_loading || _ad != null) return;
    _loading = true;
    if (!await ref.read(adServiceProvider).init()) return;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;
    await BannerAd(
      adUnitId: AdUnits.banner,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _ad = ad as BannerAd);
        },
        onAdFailedToLoad: (ad, e) {
          debugPrint('배너 광고 불러오기 실패: ${e.code}');
          ad.dispose();
        },
      ),
    ).load();
  }

  @override
  Widget build(BuildContext context) {
    final removed = ref.watch(adsRemovedProvider).value ?? true;
    if (removed) return const SizedBox.shrink();
    final ad = _ad;
    if (ad == null) {
      _load(MediaQuery.sizeOf(context).width.truncate());
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
