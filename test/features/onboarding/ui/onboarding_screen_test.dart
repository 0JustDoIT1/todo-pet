import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/onboarding/ui/onboarding_screen.dart';

void main() {
  testWidgets('시작 화면과 펫 고르기 화면이 레이아웃 오류 없이 그려진다', (tester) async {
    // 에뮬레이터(Pixel 4)와 같은 화면 크기
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: OnboardingScreen())),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('시작하기'), findsOneWidget);

    await tester.tap(find.text('시작하기'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('함께할 펫을 골라 주세요'), findsOneWidget);
  });
}
