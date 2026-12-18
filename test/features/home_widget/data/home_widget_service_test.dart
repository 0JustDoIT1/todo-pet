import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/db/app_database.dart';
import 'package:todo_pet/features/home_widget/data/home_widget_service.dart';
import 'package:todo_pet/features/home_widget/data/widget_bridge.dart';
import 'package:todo_pet/features/onboarding/data/onboarding_service.dart';
import 'package:todo_pet/features/pet/data/pet_service.dart';
import 'package:todo_pet/features/points/data/point_service.dart';
import 'package:todo_pet/features/todo/data/day_rollover_service.dart';
import 'package:todo_pet/features/todo/data/todo_service.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';
import 'package:todo_pet/features/todo/domain/todo_rules.dart';

import '../../../helpers/no_taste.dart';

/// 휴대폰 위젯 대신 저장·갱신·예약을 기록한다.
class FakeBridge implements WidgetBridge {
  final values = <String, String?>{};
  final images = <String, String>{};
  var updates = 0;
  var scheduled = <DateTime>[];
  bool isSupported = true;
  bool fail = false;

  @override
  bool get supported => isSupported;

  @override
  Future<void> save(String key, String? value) async {
    if (fail) throw Exception('플러그인 오류');
    values[key] = value;
  }

  @override
  Future<void> savePetImage(
    String key,
    String assetPath, {
    ({String speciesId, int stage, String? accessoryId})? accessory,
  }) async => images[key] = assetPath;

  @override
  Future<void> update() async => updates++;

  @override
  Future<void> scheduleUpdates(List<DateTime> times) async => scheduled = times;
}

void main() {
  late AppDatabase db;
  late FakeBridge bridge;
  late TodoService todos;
  late PetService pets;
  late HomeWidgetService service;
  var clock = DateTime(2026, 12, 7, 15);
  DateTime now() => clock;

  setUp(() {
    clock = DateTime(2026, 12, 7, 15);
    db = AppDatabase(NativeDatabase.memory());
    bridge = FakeBridge();
    final points = PointService(db, now);
    todos = TodoService(db, points, now);
    pets = PetService(db, points, now, noTaste);
    service = HomeWidgetService(bridge, todos, pets, now);
  });
  tearDown(() => db.close());

  List<dynamic> days() => jsonDecode(bridge.values['days']!) as List<dynamic>;

  test('온보딩 전에는 펫·할일을 비우고 위젯만 다시 그린다', () async {
    await service.sync();
    expect(bridge.values, {'pet_name': null, 'days': null});
    expect(bridge.images, isEmpty);
    expect(bridge.updates, 1);
  });

  test('펫 이름·기본 칸 그림·오늘과 내일 내용을 저장하고 다음 두 자정에 예약한다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await todos.add(
      const TodoDraft(type: TodoType.oneTime, title: '청소', date: '2026-12-07'),
    );
    await todos.add(
      const TodoDraft(type: TodoType.oneTime, title: '병원', date: '2026-12-08'),
    );
    await service.sync();

    expect(bridge.values['pet_name'], '나비');
    expect(bridge.images['pet_image'], 'assets/pets/cat/stage1.png');
    expect(days(), [
      {
        'date': '2026-12-07',
        'done': 0,
        'total': 1,
        'remaining': ['청소'],
        'finished': <String>[],
      },
      {
        'date': '2026-12-08',
        'done': 0,
        'total': 2,
        'remaining': ['청소', '병원'],
        'finished': <String>[],
      },
    ]);
    expect(bridge.updates, 1);
    expect(bridge.scheduled, [
      DateTime(2026, 12, 8, 0, 0, 1),
      DateTime(2026, 12, 9, 0, 0, 1),
    ]);
  });

  test('입은 색상 시트를 쓴다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    await (db.update(
      db.pets,
    )).write(const PetsCompanion(skinId: Value('cat_black')));
    await service.sync();
    expect(bridge.images['pet_image'], 'assets/pets/cat/stage1_black.png');
  });

  test('미리 만든 내일 내용은 실제로 날짜를 넘긴 뒤의 오늘 목록과 같다', () async {
    await OnboardingService(db, pets).finish(speciesId: 'cat', petName: '나비');
    for (final draft in [
      const TodoDraft(type: TodoType.oneTime, title: '청소', date: '2026-12-07'),
      const TodoDraft(type: TodoType.oneTime, title: '빨래', date: '2026-12-07'),
      const TodoDraft(type: TodoType.oneTime, title: '병원', date: '2026-12-08'),
      const TodoDraft(
        type: TodoType.repeat,
        title: '물',
        repeatWeekdays: TodoRules.everyDay,
      ),
    ]) {
      await todos.add(draft);
    }
    final list = await todos.todayList();
    await todos.complete(list.firstWhere((t) => t.todo.title == '청소').todo.id);
    await todos.complete(list.firstWhere((t) => t.todo.title == '물').todo.id);
    await service.sync();
    final tomorrow = days()[1] as Map<String, dynamic>;

    clock = DateTime(2026, 12, 8, 9);
    await DayRolloverService(db, now).run();
    final real = await service.days('2026-12-08');
    expect(real.first, tomorrow);
    expect(tomorrow['remaining'], ['빨래', '병원', '물']);
  });

  test('위젯이 없는 플랫폼에서는 아무것도 하지 않는다', () async {
    bridge.isSupported = false;
    await service.sync();
    expect(bridge.updates, 0);
  });

  test('저장이 실패해도 예외를 밖으로 던지지 않는다', () async {
    bridge.fail = true;
    await service.sync();
    expect(bridge.updates, 0);
  });
}
