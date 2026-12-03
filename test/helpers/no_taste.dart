/// 취향과 상관없는 테스트용: 있는 먹이·배경과 겹치지 않는 값이라 좋아하는 것이 없는 펫이 된다.
/// (취향은 무작위라 그대로 두면 먹이 효과·기분 감소가 테스트마다 달라진다.)
({String foodId, String backgroundId}) noTaste() =>
    (foodId: 'none', backgroundId: 'none');
