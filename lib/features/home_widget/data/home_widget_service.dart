import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../pet/data/pet_service.dart';
import '../../pet/ui/pet_sprite.dart';
import '../../todo/data/todo_service.dart';
import '../../todo/domain/todo_enums.dart';
import '../domain/widget_rules.dart';
import 'widget_bridge.dart';

/// 홈 위젯 내용 맞추기 (PRD 3.16). 앱을 열 때·자정·할일이 바뀔 때·앱에서 나갈 때 부른다.
class HomeWidgetService {
  HomeWidgetService(this._bridge, this._todos, this._pets, this._now);

  final WidgetBridge _bridge;
  final TodoService _todos;
  final PetService _pets;
  final DateTime Function() _now;

  /// 위젯이 읽는 값 이름 (Kotlin 쪽과 같아야 한다).
  static const petNameKey = 'pet_name';
  static const petImageKey = 'pet_image';
  static const daysKey = 'days';

  /// 오늘·내일 내용을 저장하고 위젯을 다시 그린다. 다음 두 번의 자정에 다시 그리게 예약해서
  /// 앱을 열지 않아도 자정에 내일 목록으로 바뀐다(그다음 날은 앱을 열라는 문구).
  /// 실패해도 앱 사용은 막지 않는다.
  Future<void> sync() async {
    if (!_bridge.supported) return;
    try {
      final now = _now();
      final today = dateKey(now);
      final pet = await _pets.activePet();
      if (pet == null) {
        await _bridge.save(petNameKey, null);
        await _bridge.save(daysKey, null);
      } else {
        await _bridge.save(petNameKey, pet.pet.name);
        await _bridge.savePetImage(
          petImageKey,
          petSheetPath(
            speciesId: pet.pet.speciesId,
            stage: pet.pet.stage,
            skinId: pet.pet.skinId,
          ),
          accessory: (
            speciesId: pet.pet.speciesId,
            stage: pet.pet.stage,
            accessoryId: pet.pet.accessoryId,
          ),
        );
        await _bridge.save(daysKey, jsonEncode(await days(today)));
      }
      await _bridge.update();
      final midnight = DateTime(now.year, now.month, now.day + 1);
      await _bridge.scheduleUpdates([
        midnight.add(const Duration(seconds: 1)),
        DateTime(now.year, now.month, now.day + 2, 0, 0, 1),
      ]);
    } catch (e) {
      debugPrint('홈 위젯 갱신 실패: ${e.runtimeType}');
    }
  }

  /// 위젯에 넘길 오늘·내일 (JSON 목록).
  Future<List<Map<String, Object>>> days(String today) async {
    final todayItems = [
      for (final t in await _todos.todayList())
        (
          id: t.todo.id,
          title: t.todo.title,
          repeat: t.todo.type == TodoType.repeat,
          done: t.status == OccurrenceStatus.completed,
        ),
    ];
    final tomorrow = addDays(today, 1);
    final scheduled = [
      for (final t in await _todos.listForDate(tomorrow))
        (
          id: t.todo.id,
          title: t.todo.title,
          repeat: t.todo.type == TodoType.repeat,
          done: false,
        ),
    ];
    return [
      WidgetRules.today(today, todayItems).toJson(),
      WidgetRules.tomorrow(
        tomorrow,
        today: todayItems,
        scheduled: scheduled,
      ).toJson(),
    ];
  }
}

final homeWidgetServiceProvider = Provider<HomeWidgetService>(
  (ref) => HomeWidgetService(
    ref.watch(widgetBridgeProvider),
    ref.watch(todoServiceProvider),
    ref.watch(petServiceProvider),
    ref.watch(nowProvider),
  ),
);
