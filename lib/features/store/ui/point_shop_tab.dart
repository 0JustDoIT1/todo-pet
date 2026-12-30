import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../../todo/ui/todo_providers.dart';
import '../data/store_client.dart';
import '../data/store_service.dart';
import '../domain/store_products.dart';
import '../../../core/ui/app_toast.dart';

/// 스토어 가격 표시 (상품 id → 가격). 못 불러오면 빈 맵이라 초기값 가격을 보여 준다.
final storePricesProvider = FutureProvider<Map<String, String>>(
  (ref) => ref.watch(storeServiceProvider).prices(),
);

/// 포인트 창 내용 (PRD 3.20): 포인트 묶음 4가지와 광고 제거. 포인트 칩을 누르면 연다.
class PointShopTab extends ConsumerWidget {
  const PointShopTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prices = ref.watch(storePricesProvider).value ?? const {};
    final adsRemoved = ref.watch(adsRemovedProvider).value ?? false;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const SectionHeader(title: '포인트', icon: Icons.monetization_on_outlined),
        GroupCard(
          children: [
            for (final pack in pointPacks)
              MenuRow(
                icon: Icons.paid_outlined,
                title: '${pack.points}P',
                chevron: false,
                trailing: _BuyButton(
                  label: prices[pack.id] ?? pack.defaultPrice,
                  onPressed: () => buyProduct(context, ref, pack.id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: '광고 제거', icon: Icons.block_outlined),
        GroupCard(
          children: [
            MenuRow(
              icon: Icons.do_not_disturb_on_outlined,
              title: '광고 없이 쓰기',
              subtitle: '앱을 켤 때 광고와 아래 배너가 사라져요',
              chevron: false,
              trailing: _BuyButton(
                label: adsRemoved
                    ? '구매함'
                    : prices[removeAdsProductId] ?? removeAdsDefaultPrice,
                onPressed: adsRemoved
                    ? null
                    : () => buyProduct(context, ref, removeAdsProductId),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BuyButton extends StatelessWidget {
  const _BuyButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: context.palette.pink,
      minimumSize: const Size(88, 36),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}

/// 상품을 사고 결과를 안내한다.
Future<void> buyProduct(
  BuildContext context,
  WidgetRef ref,
  String productId,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final store = ref.read(storeServiceProvider);
  if (!await store.available) {
    _show(messenger, '지금은 구매할 수 없어요');
    return;
  }
  final result = await store.buy(productId);
  ref.invalidate(balanceProvider);
  final pack = pointPackById(productId);
  switch (result) {
    case BuyDone():
      _show(
        messenger,
        pack == null ? '광고가 사라졌어요. 고마워요!' : '${pack.points}P를 받았어요. 고마워요!',
      );
    case BuyCancelled():
      break;
    case BuyFailed():
      _show(messenger, '구매하지 못했어요. 잠시 뒤 다시 해 주세요');
  }
}

/// 구매 복원 (설정). 광고 제거와 못 받은 포인트를 되살린다.
Future<void> restorePurchases(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final restored = await ref.read(storeServiceProvider).restore();
  ref.invalidate(balanceProvider);
  _show(messenger, switch (restored) {
    null => '지금은 구매 정보를 불러올 수 없어요',
    true => '광고 제거를 되살렸어요',
    false => '되살릴 구매가 없어요',
  });
}

void _show(ScaffoldMessengerState messenger, String text) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(appToast(text));
