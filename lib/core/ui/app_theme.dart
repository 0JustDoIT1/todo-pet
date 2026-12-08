import 'package:flutter/material.dart';

/// 투두펫 화면 색 한 벌 (PRD 3.11 화면 테마). 밝게: 크림·복숭아 바탕, 갈색 글자·테두리,
/// 분홍 강조 (참고 디자인 2026-11-27). 어둡게: 같은 결의 짙은 갈색 바탕, 크림 글자.
/// 그림(펫·아이템·배경)은 테마와 상관없이 그대로다.
/// 화면 코드에서는 `context.palette.ink`처럼 지금 테마의 색을 쓴다.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.cream,
    required this.paper,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.pink,
    required this.pinkSoft,
    required this.butter,
    required this.coin,
    required this.mood,
    required this.hunger,
    required this.affection,
    required this.cardHigh,
    required this.cardHighest,
    required this.saturday,
    required this.sunday,
    required this.sage,
    required this.sageSoft,
  });

  /// 화면 바탕
  final Color cream;

  /// 카드·시트 바탕
  final Color paper;

  /// 글자와 진한 테두리
  final Color ink;

  /// 보조 글자
  final Color inkSoft;

  /// 연한 테두리·구분선
  final Color line;

  /// 강조(선택된 탭, 주 버튼)
  final Color pink;

  /// 선택 배경
  final Color pinkSoft;

  /// 노란 버튼·포인트 알약 바탕
  final Color butter;

  /// 포인트 동전
  final Color coin;

  /// 상태 게이지
  final Color mood;
  final Color hunger;
  final Color affection;

  /// 한 단계·두 단계 짙은 카드 바탕 (ColorScheme surfaceContainerHigh/Highest)
  final Color cardHigh;
  final Color cardHighest;

  /// 달력 토요일(파랑 계열)·일요일(빨강 계열) 글자
  final Color saturday;
  final Color sunday;

  /// 연두(세이지) 포인트(섹션 아이콘·계정 줄)와 그 연한 바탕
  final Color sage;
  final Color sageSoft;

  static const light = AppPalette(
    cream: Color(0xFFFFF8EF),
    paper: Color(0xFFFFFDF8),
    ink: Color(0xFF5B4037),
    inkSoft: Color(0xFF8D6E63),
    line: Color(0xFFEBD5C7),
    pink: Color(0xFFF08A8A),
    pinkSoft: Color(0xFFFDE3E1),
    butter: Color(0xFFFFEBAF),
    coin: Color(0xFFF5B93E),
    mood: Color(0xFFF49CA8),
    hunger: Color(0xFFF7C948),
    affection: Color(0xFFE57373),
    cardHigh: Color(0xFFFFF3E6),
    cardHighest: Color(0xFFF8E8DA),
    saturday: Color(0xFF4A7BD0),
    sunday: Color(0xFFE0555A),
    sage: Color(0xFF8FA876),
    sageSoft: Color(0xFFE6EBD3),
  );

  /// 어두운 테마 (초기값). 바탕은 짙은 갈색, 글자는 크림, 강조 분홍은 그대로.
  static const dark = AppPalette(
    cream: Color(0xFF241C18),
    paper: Color(0xFF30251F),
    ink: Color(0xFFF5E6DA),
    inkSoft: Color(0xFFC2AA9C),
    line: Color(0xFF4D3C33),
    pink: Color(0xFFF08A8A),
    pinkSoft: Color(0xFF55332F),
    butter: Color(0xFF5E4C25),
    coin: Color(0xFFF5B93E),
    mood: Color(0xFFF49CA8),
    hunger: Color(0xFFF7C948),
    affection: Color(0xFFE57373),
    cardHigh: Color(0xFF3A2D26),
    cardHighest: Color(0xFF44352D),
    saturday: Color(0xFF8FB3F0),
    sunday: Color(0xFFF4898C),
    sage: Color(0xFFA9C08F),
    sageSoft: Color(0xFF3A3F2C),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      cream: l(cream, other.cream),
      paper: l(paper, other.paper),
      ink: l(ink, other.ink),
      inkSoft: l(inkSoft, other.inkSoft),
      line: l(line, other.line),
      pink: l(pink, other.pink),
      pinkSoft: l(pinkSoft, other.pinkSoft),
      butter: l(butter, other.butter),
      coin: l(coin, other.coin),
      mood: l(mood, other.mood),
      hunger: l(hunger, other.hunger),
      affection: l(affection, other.affection),
      cardHigh: l(cardHigh, other.cardHigh),
      cardHighest: l(cardHighest, other.cardHighest),
      saturday: l(saturday, other.saturday),
      sunday: l(sunday, other.sunday),
      sage: l(sage, other.sage),
      sageSoft: l(sageSoft, other.sageSoft),
    );
  }
}

/// 지금 테마의 화면 색.
extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

/// 제목·버튼·숫자용 둥근 글꼴. 굵기는 하나뿐이라 굵게 지정하지 않는다.
const displayFont = 'Jua';

TextStyle? _display(TextStyle? s) =>
    s?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w400);

/// 밝은 테마 / 어두운 테마. 그림 위에 글자를 쓰는 화면(시작·스플래시)은 늘 밝은 테마를 쓴다.
ThemeData buildAppTheme([Brightness brightness = Brightness.light]) {
  final c = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final scheme = ColorScheme.fromSeed(seedColor: c.pink, brightness: brightness)
      .copyWith(
        primary: c.pink,
        onPrimary: Colors.white,
        primaryContainer: c.pinkSoft,
        onPrimaryContainer: c.ink,
        secondary: c.coin,
        // 고른 칸(SegmentedButton·FilterChip) 바탕. 어두운 테마의 버터색은 칙칙해서 분홍 계열
        secondaryContainer: brightness == Brightness.dark
            ? c.pinkSoft
            : c.butter,
        onSecondaryContainer: c.ink,
        surface: c.cream,
        onSurface: c.ink,
        onSurfaceVariant: c.inkSoft,
        surfaceContainerLowest: c.paper,
        surfaceContainerLow: c.paper,
        surfaceContainer: c.paper,
        surfaceContainerHigh: c.cardHigh,
        surfaceContainerHighest: c.cardHighest,
        outline: c.ink,
        outlineVariant: c.line,
      );

  final base = ThemeData(colorScheme: scheme);
  // ThemeData의 textTheme에는 글자 크기가 없다(화면에서 언어별로 합쳐짐). 테마 안에서
  // 크기를 쓰려고 한국어(dense) 크기를 미리 합친다.
  final t = base.typography.dense.merge(base.textTheme);
  final textTheme = t
      .copyWith(
        displayLarge: _display(t.displayLarge),
        displayMedium: _display(t.displayMedium),
        displaySmall: _display(t.displaySmall),
        headlineLarge: _display(t.headlineLarge),
        headlineMedium: _display(t.headlineMedium),
        headlineSmall: _display(t.headlineSmall),
        titleLarge: _display(t.titleLarge),
        titleMedium: _display(t.titleMedium),
        titleSmall: _display(t.titleSmall),
        labelLarge: _display(t.labelLarge),
      )
      .apply(bodyColor: c.ink, displayColor: c.ink);

  const stadium = StadiumBorder();
  final rounded20 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
    side: BorderSide(color: c.line, width: 1.5),
  );

  return base.copyWith(
    extensions: [c],
    scaffoldBackgroundColor: c.cream,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: c.cream,
      foregroundColor: c.ink,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: textTheme.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: c.paper,
      elevation: 0,
      shape: rounded20,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: stadium,
        textStyle: textTheme.titleMedium,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: stadium,
        foregroundColor: c.ink,
        side: BorderSide(color: c.ink, width: 1.5),
        textStyle: textTheme.titleMedium,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.ink,
        textStyle: textTheme.titleSmall,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.pink,
      foregroundColor: Colors.white,
      shape: StadiumBorder(side: BorderSide(color: c.ink, width: 2)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.paper,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.pinkSoft,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      height: 72,
      labelTextStyle: WidgetStatePropertyAll(
        textTheme.labelLarge?.copyWith(color: c.ink),
      ),
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: c.ink, size: 28)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.paper,
      side: BorderSide(color: c.line, width: 1.5),
      shape: stadium,
      labelStyle: textTheme.labelLarge?.copyWith(color: c.ink),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.paper,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: textTheme.titleLarge?.copyWith(color: c.ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.paper,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.line, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.line, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.pink, width: 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: TextStyle(color: c.cream),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.pink,
      linearTrackColor: c.line,
    ),
    dividerTheme: DividerThemeData(color: c.line),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        side: BorderSide(color: c.line, width: 1.5),
        backgroundColor: c.paper,
        foregroundColor: c.ink,
        selectedBackgroundColor: scheme.secondaryContainer,
        selectedForegroundColor: c.ink,
        textStyle: textTheme.titleSmall,
      ),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: c.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      helpTextStyle: textTheme.titleLarge?.copyWith(color: c.ink),
      dialBackgroundColor: c.cream,
      dialHandColor: c.pink,
      dialTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : c.ink,
      ),
      hourMinuteColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.pinkSoft : c.cardHigh,
      ),
      hourMinuteTextColor: c.ink,
      hourMinuteShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      dayPeriodColor: c.pinkSoft,
      dayPeriodTextColor: c.ink,
      dayPeriodBorderSide: BorderSide(color: c.line, width: 1.5),
      dayPeriodShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      entryModeIconColor: c.ink,
      cancelButtonStyle: OutlinedButton.styleFrom(
        foregroundColor: c.ink,
        backgroundColor: c.cardHigh,
        side: BorderSide(color: c.line, width: 1.5),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22),
      ),
      confirmButtonStyle: FilledButton.styleFrom(
        backgroundColor: c.pink,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22),
      ),
    ),
    listTileTheme: ListTileThemeData(iconColor: c.ink),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: BorderSide(color: c.ink, width: 1.5),
    ),
    // 선택한 탭을 분홍 알약으로 채운다 (PillTabBar가 바깥 테두리를 그림).
    tabBarTheme: TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: c.inkSoft,
      indicator: BoxDecoration(
        color: c.pink,
        borderRadius: BorderRadius.circular(14),
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: textTheme.titleMedium,
      unselectedLabelStyle: textTheme.titleMedium,
      dividerHeight: 0,
      splashBorderRadius: BorderRadius.circular(14),
    ),
  );
}
