import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/notifications/data/notification_scheduler.dart';

void main() {
  test('알림 큰 아이콘 파일 이름은 계열과 시트 이름으로 겹치지 않게 만든다', () {
    expect(
      LocalNotificationScheduler.iconFileName(
        'assets/pets/dog/stage1_choco.png',
      ),
      'dog_stage1_choco.png',
    );
    expect(
      LocalNotificationScheduler.iconFileName(
        'assets/pets/cat/stage1_choco.png',
      ),
      isNot(
        LocalNotificationScheduler.iconFileName(
          'assets/pets/dog/stage1_choco.png',
        ),
      ),
    );
  });
}
