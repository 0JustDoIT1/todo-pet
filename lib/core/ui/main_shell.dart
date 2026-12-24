import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/ads/ui/banner_ad_bar.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import '../../features/shop/ui/shop_screen.dart';
import '../../features/todo/ui/todo_screen.dart';
import 'main_tab.dart';

/// 하단 탭(홈·할일·상점·설정) 화면. PRD 7장.
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const _screens = [
    HomeScreen(),
    TodoScreen(),
    ShopScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(mainTabProvider);
    return Scaffold(
      // IndexedStack은 숨은 탭의 애니메이션도 계속 돌려서(홈 펫이 초당 60번 다시 그려짐)
      // 보이는 탭만 움직이게 한다.
      body: IndexedStack(
        index: tab.index,
        children: [
          for (var i = 0; i < _screens.length; i++)
            TickerMode(enabled: i == tab.index, child: _screens[i]),
        ],
      ),
      // 배너 광고는 할일·상점·설정 탭 아래에만 (PRD 3.21). 홈에서는 숨기되 다시 불러오지 않게 둔다.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Offstage(offstage: tab == MainTab.home, child: const BannerAdBar()),
          NavigationBar(
            selectedIndex: tab.index,
            onDestinationSelected: (i) =>
                ref.read(mainTabProvider.notifier).select(MainTab.values[i]),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                label: '홈',
              ),
              NavigationDestination(icon: Icon(Icons.checklist), label: '할일'),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                label: '상점',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                label: '설정',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
