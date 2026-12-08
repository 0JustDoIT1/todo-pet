import 'package:todo_pet/features/pet/data/pet_service.dart';

/// 테스트용: 먹이를 하나 사서 바로 준다 (먹이 보관, PRD 3.5).
extension BuyThenFeed on PetService {
  Future<FeedResult> buyThenFeed(String foodId) async {
    await buyFood(foodId);
    return feed(foodId);
  }
}
