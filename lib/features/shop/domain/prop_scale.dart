/// 방에 놓을 때 소품 크기 배율 (기본 1.0 = 72dp 칸). 실제 크기 차이를 조금 살린다:
/// 텐트·미끄럼틀처럼 큰 것은 크게, 책·솔방울처럼 작은 것은 작게. 그림 바닥 가운데를 기준으로
/// 키우고 줄인다. 상점·꾸미기 칸의 그림은 배율 없이 같은 크기. 값은 초기값.
library;

const _propScales = <String, double>{
  // 크게
  'prop_tent': 1.5,
  'prop_slide': 1.5,
  'prop_xmas_tree': 1.5,
  'prop_pet_house': 1.45,
  'prop_garden_bench': 1.3,
  'prop_stove': 1.3,
  'prop_ball_pit': 1.3,
  'prop_cafe_table': 1.25,
  'prop_tea_table': 1.25,
  'prop_picnic_mat': 1.3,
  'prop_lamp': 1.3,
  'prop_rattan_bed': 1.25,
  'prop_beanbag': 1.2,
  'prop_paw_rug': 1.2,
  'prop_blanket': 1.1,
  'prop_plant': 1.1,
  'prop_campfire': 1.1,
  // 작게
  'prop_log_stool': 0.9,
  'prop_tulips': 0.85,
  'prop_watering_can': 0.8,
  'prop_watermelon': 0.8,
  'prop_gift_box': 0.8,
  'prop_beach_ball': 0.8,
  'prop_blocks': 0.8,
  'prop_tangerines': 0.75,
  'prop_star_lamp': 0.75,
  'prop_yut': 0.75,
  'prop_bingsu': 0.7,
  'prop_books': 0.7,
  'prop_ball': 0.65,
  'prop_bokjumeoni': 0.65,
  'prop_songpyeon': 0.65,
  'prop_musicbox': 0.6,
  'prop_jegi': 0.6,
  'prop_pinecones': 0.6,
};

/// 소품 크기 배율. 표에 없으면 1.0.
double propScale(String propId) => _propScales[propId] ?? 1.0;
