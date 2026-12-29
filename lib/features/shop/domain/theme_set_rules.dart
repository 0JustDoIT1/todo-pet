import 'limited_rules.dart';
import 'pet_flair.dart';
import 'shop_items.dart';

/// 테마 모음 하나 (PRD 3.30): 기본을 뺀 일반 테마나 계절·기념일 테마.
class ThemeSet {
  const ThemeSet({
    required this.id,
    required this.label,
    required this.title,
    this.theme,
    this.period,
  });

  /// 이유 키(`set:<id>`)와 업적 표에 남으므로 바꾸지 않는다.
  final String id;
  final String label;

  /// 다 모으면 받는 칭호.
  final String title;

  final ItemTheme? theme;
  final LimitedPeriod? period;

  String get key => 'set:$id';

  /// 모아야 하는 아이템 (상점 테마 화면과 같은 목록).
  List<ShopItem> get items => [
    for (final kind in [ItemKind.background, ItemKind.prop])
      for (final i in shopItems)
        if (i.kind == kind && _belongs(i)) i,
  ];

  /// 그 테마의 배경 (계절·기념일은 없음).
  ShopItem? get background {
    for (final i in items) {
      if (i.kind == ItemKind.background) return i;
    }
    return null;
  }

  List<ShopItem> get props => [
    for (final i in items)
      if (i.kind == ItemKind.prop) i,
  ];

  bool _belongs(ShopItem i) => period != null
      ? i.limited == period
      : i.limited == null && i.footprints == null && i.theme == theme;
}

/// 테마 모으기 규칙 (PRD 3.30). 칭호·수치는 초기값.
abstract final class ThemeSetRules {
  /// 다 모으면 받는 발자국.
  static const footprints = 3;

  /// 테마 방을 다 꾸몄을 때 멈출 때마다 특별 행동을 할 확률.
  static const fullRoomChance = 0.15;

  static const _themeTitles = {
    ItemTheme.cafe: '카페 단골',
    ItemTheme.camping: '캠핑 마니아',
    ItemTheme.winter: '오두막 주인',
    ItemTheme.hanok: '한옥 집사',
    ItemTheme.summer: '피서 대장',
    ItemTheme.playroom: '놀이방 대장',
    ItemTheme.study: '서재 주인',
    ItemTheme.greenhouse: '온실 정원사',
    ItemTheme.bakery: '빵집 단골',
    ItemTheme.music: '음악실 연주가',
    ItemTheme.workshop: '공방 장인',
    ItemTheme.bathroom: '목욕 대장',
  };

  static const _periodTitles = {
    LimitedPeriod.spring: '봄 소풍객',
    LimitedPeriod.summer: '여름 바캉스',
    LimitedPeriod.autumn: '가을 산책가',
    LimitedPeriod.winter: '겨울 이불러',
    LimitedPeriod.seollal: '설날 복덩이',
    LimitedPeriod.chuseok: '한가위 달님',
    LimitedPeriod.christmas: '산타 도우미',
  };

  static final List<ThemeSet> all = [
    for (final t in ItemTheme.values)
      if (_themeTitles[t] case final title?)
        ThemeSet(id: t.name, label: t.label, title: title, theme: t),
    for (final p in LimitedPeriod.values)
      ThemeSet(
        id: 'season_${p.name}',
        label: p.label,
        title: _periodTitles[p]!,
        period: p,
      ),
  ];

  static ThemeSet? byKey(String key) {
    for (final s in all) {
      if (s.key == key) return s;
    }
    return null;
  }

  /// 일반 테마 [theme]의 모음.
  static ThemeSet? ofTheme(ItemTheme theme) {
    for (final s in all) {
      if (s.theme == theme) return s;
    }
    return null;
  }

  /// [owned] 아이템 id로 다 모았는지. 아이템이 없는 모음은 완성으로 보지 않는다.
  static bool complete(ThemeSet set, Set<String> owned) {
    final items = set.items;
    return items.isNotEmpty && items.every((i) => owned.contains(i.id));
  }

  /// 장착한 배경 [backgroundId]의 테마 모음. 기본·일반 배경이면 null.
  static ThemeSet? ofBackground(String? backgroundId) {
    if (backgroundId == null) return null;
    final item = shopItemById(backgroundId);
    if (item == null || item.limited != null || item.footprints != null) {
      return null;
    }
    return ofTheme(item.theme);
  }

  /// 테마 방을 다 꾸몄는지: 그 테마 배경을 장착하고 그 테마 소품을 모두 놓았다.
  static bool fullRoom(String? backgroundId, Set<String> placedPropIds) {
    final set = ofBackground(backgroundId);
    if (set == null) return false;
    final props = set.props;
    return props.isNotEmpty && props.every((p) => placedPropIds.contains(p.id));
  }
}

/// 테마 방 분위기 입자가 움직이는 방식 (PRD 3.33).
enum AmbienceDrift {
  /// 아래에서 위로 천천히 오르며 옅어진다(김·비눗방울)
  rise,

  /// 위에서 아래로 살랑이며 내려온다(눈발·꽃잎)
  fall,

  /// 제자리 근처를 맴돈다(반딧불·나비)
  float,

  /// 제자리에서 깜빡인다(먼지 반짝임)
  twinkle,
}

/// 테마 방 분위기 (PRD 3.33): 입자(null이면 코드로 그리는 김)와 움직임.
typedef Ambience = ({Particle? particle, AmbienceDrift drift});

abstract final class AmbienceRules {
  /// 한 번에 보이는 입자 수.
  static const count = 4;

  static const _byTheme = <ItemTheme, Ambience>{
    ItemTheme.cafe: (particle: null, drift: AmbienceDrift.rise),
    ItemTheme.camping: (particle: Particle.firefly, drift: AmbienceDrift.float),
    ItemTheme.winter: (particle: Particle.snowflake, drift: AmbienceDrift.fall),
    ItemTheme.hanok: (particle: Particle.petal, drift: AmbienceDrift.fall),
    ItemTheme.summer: (particle: Particle.droplet, drift: AmbienceDrift.fall),
    ItemTheme.playroom: (particle: Particle.bubble, drift: AmbienceDrift.rise),
    ItemTheme.study: (particle: Particle.sparkle, drift: AmbienceDrift.twinkle),
    ItemTheme.greenhouse: (
      particle: Particle.butterfly,
      drift: AmbienceDrift.float,
    ),
    ItemTheme.bakery: (particle: Particle.flour, drift: AmbienceDrift.fall),
    ItemTheme.music: (particle: Particle.note, drift: AmbienceDrift.float),
    ItemTheme.workshop: (particle: Particle.sawdust, drift: AmbienceDrift.fall),
    ItemTheme.bathroom: (particle: Particle.foam, drift: AmbienceDrift.rise),
  };

  /// 장착한 배경의 분위기. 테마 배경이 아니면 null.
  static Ambience? of(String? backgroundId) {
    final set = ThemeSetRules.ofBackground(backgroundId);
    return set?.theme == null ? null : _byTheme[set!.theme];
  }
}
