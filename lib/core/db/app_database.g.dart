// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TodosTable extends Todos with TableInfo<$TodosTable, Todo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TodoType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TodoType>($TodosTable.$convertertype);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Difficulty, String> difficulty =
      GeneratedColumn<String>(
        'difficulty',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Difficulty>($TodosTable.$converterdifficulty);
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalDateMeta = const VerificationMeta(
    'originalDate',
  );
  @override
  late final GeneratedColumn<String> originalDate = GeneratedColumn<String>(
    'original_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatWeekdaysMeta = const VerificationMeta(
    'repeatWeekdays',
  );
  @override
  late final GeneratedColumn<int> repeatWeekdays = GeneratedColumn<int>(
    'repeat_weekdays',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeMinuteMeta = const VerificationMeta(
    'timeMinute',
  );
  @override
  late final GeneratedColumn<int> timeMinute = GeneratedColumn<int>(
    'time_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    difficulty,
    categoryId,
    date,
    originalDate,
    repeatWeekdays,
    timeMinute,
    startDate,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Todo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('original_date')) {
      context.handle(
        _originalDateMeta,
        originalDate.isAcceptableOrUnknown(
          data['original_date']!,
          _originalDateMeta,
        ),
      );
    }
    if (data.containsKey('repeat_weekdays')) {
      context.handle(
        _repeatWeekdaysMeta,
        repeatWeekdays.isAcceptableOrUnknown(
          data['repeat_weekdays']!,
          _repeatWeekdaysMeta,
        ),
      );
    }
    if (data.containsKey('time_minute')) {
      context.handle(
        _timeMinuteMeta,
        timeMinute.isAcceptableOrUnknown(data['time_minute']!, _timeMinuteMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Todo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Todo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: $TodosTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      difficulty: $TodosTable.$converterdifficulty.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}difficulty'],
        )!,
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      ),
      originalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_date'],
      ),
      repeatWeekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_weekdays'],
      ),
      timeMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_minute'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TodosTable createAlias(String alias) {
    return $TodosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TodoType, String, String> $convertertype =
      const EnumNameConverter<TodoType>(TodoType.values);
  static JsonTypeConverter2<Difficulty, String, String> $converterdifficulty =
      const EnumNameConverter<Difficulty>(Difficulty.values);
}

class Todo extends DataClass implements Insertable<Todo> {
  final int id;
  final TodoType type;
  final String title;
  final Difficulty difficulty;
  final String? categoryId;

  /// 원타임·체크리스트의 현재 날짜. 이월하면 바뀐다.
  final String? date;

  /// 처음 정한 날짜. "N일 지연" 표시에 쓴다.
  final String? originalDate;

  /// 반복 요일 비트마스크 (월=1, 화=2, … 일=64). 매일은 127.
  final int? repeatWeekdays;

  /// 알림 시각 (하루 중 몇 분째, 0~1439). 비면 시각 없음 (v10, PRD 3.1).
  final int? timeMinute;

  /// 만든 날. 반복 할일은 이 날부터 결석을 기록한다.
  final String startDate;
  final DateTime createdAt;

  /// 삭제는 표시만 한다(지난 기록과 포인트 보존).
  final DateTime? deletedAt;
  const Todo({
    required this.id,
    required this.type,
    required this.title,
    required this.difficulty,
    this.categoryId,
    this.date,
    this.originalDate,
    this.repeatWeekdays,
    this.timeMinute,
    required this.startDate,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<String>($TodosTable.$convertertype.toSql(type));
    }
    map['title'] = Variable<String>(title);
    {
      map['difficulty'] = Variable<String>(
        $TodosTable.$converterdifficulty.toSql(difficulty),
      );
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<String>(date);
    }
    if (!nullToAbsent || originalDate != null) {
      map['original_date'] = Variable<String>(originalDate);
    }
    if (!nullToAbsent || repeatWeekdays != null) {
      map['repeat_weekdays'] = Variable<int>(repeatWeekdays);
    }
    if (!nullToAbsent || timeMinute != null) {
      map['time_minute'] = Variable<int>(timeMinute);
    }
    map['start_date'] = Variable<String>(startDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TodosCompanion toCompanion(bool nullToAbsent) {
    return TodosCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      difficulty: Value(difficulty),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      originalDate: originalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(originalDate),
      repeatWeekdays: repeatWeekdays == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatWeekdays),
      timeMinute: timeMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(timeMinute),
      startDate: Value(startDate),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Todo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Todo(
      id: serializer.fromJson<int>(json['id']),
      type: $TodosTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      title: serializer.fromJson<String>(json['title']),
      difficulty: $TodosTable.$converterdifficulty.fromJson(
        serializer.fromJson<String>(json['difficulty']),
      ),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      date: serializer.fromJson<String?>(json['date']),
      originalDate: serializer.fromJson<String?>(json['originalDate']),
      repeatWeekdays: serializer.fromJson<int?>(json['repeatWeekdays']),
      timeMinute: serializer.fromJson<int?>(json['timeMinute']),
      startDate: serializer.fromJson<String>(json['startDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(
        $TodosTable.$convertertype.toJson(type),
      ),
      'title': serializer.toJson<String>(title),
      'difficulty': serializer.toJson<String>(
        $TodosTable.$converterdifficulty.toJson(difficulty),
      ),
      'categoryId': serializer.toJson<String?>(categoryId),
      'date': serializer.toJson<String?>(date),
      'originalDate': serializer.toJson<String?>(originalDate),
      'repeatWeekdays': serializer.toJson<int?>(repeatWeekdays),
      'timeMinute': serializer.toJson<int?>(timeMinute),
      'startDate': serializer.toJson<String>(startDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Todo copyWith({
    int? id,
    TodoType? type,
    String? title,
    Difficulty? difficulty,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> date = const Value.absent(),
    Value<String?> originalDate = const Value.absent(),
    Value<int?> repeatWeekdays = const Value.absent(),
    Value<int?> timeMinute = const Value.absent(),
    String? startDate,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Todo(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    difficulty: difficulty ?? this.difficulty,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    date: date.present ? date.value : this.date,
    originalDate: originalDate.present ? originalDate.value : this.originalDate,
    repeatWeekdays: repeatWeekdays.present
        ? repeatWeekdays.value
        : this.repeatWeekdays,
    timeMinute: timeMinute.present ? timeMinute.value : this.timeMinute,
    startDate: startDate ?? this.startDate,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Todo copyWithCompanion(TodosCompanion data) {
    return Todo(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      date: data.date.present ? data.date.value : this.date,
      originalDate: data.originalDate.present
          ? data.originalDate.value
          : this.originalDate,
      repeatWeekdays: data.repeatWeekdays.present
          ? data.repeatWeekdays.value
          : this.repeatWeekdays,
      timeMinute: data.timeMinute.present
          ? data.timeMinute.value
          : this.timeMinute,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Todo(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('difficulty: $difficulty, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('originalDate: $originalDate, ')
          ..write('repeatWeekdays: $repeatWeekdays, ')
          ..write('timeMinute: $timeMinute, ')
          ..write('startDate: $startDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    difficulty,
    categoryId,
    date,
    originalDate,
    repeatWeekdays,
    timeMinute,
    startDate,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Todo &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.difficulty == this.difficulty &&
          other.categoryId == this.categoryId &&
          other.date == this.date &&
          other.originalDate == this.originalDate &&
          other.repeatWeekdays == this.repeatWeekdays &&
          other.timeMinute == this.timeMinute &&
          other.startDate == this.startDate &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class TodosCompanion extends UpdateCompanion<Todo> {
  final Value<int> id;
  final Value<TodoType> type;
  final Value<String> title;
  final Value<Difficulty> difficulty;
  final Value<String?> categoryId;
  final Value<String?> date;
  final Value<String?> originalDate;
  final Value<int?> repeatWeekdays;
  final Value<int?> timeMinute;
  final Value<String> startDate;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  const TodosCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.date = const Value.absent(),
    this.originalDate = const Value.absent(),
    this.repeatWeekdays = const Value.absent(),
    this.timeMinute = const Value.absent(),
    this.startDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  TodosCompanion.insert({
    this.id = const Value.absent(),
    required TodoType type,
    required String title,
    required Difficulty difficulty,
    this.categoryId = const Value.absent(),
    this.date = const Value.absent(),
    this.originalDate = const Value.absent(),
    this.repeatWeekdays = const Value.absent(),
    this.timeMinute = const Value.absent(),
    required String startDate,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
  }) : type = Value(type),
       title = Value(title),
       difficulty = Value(difficulty),
       startDate = Value(startDate),
       createdAt = Value(createdAt);
  static Insertable<Todo> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? difficulty,
    Expression<String>? categoryId,
    Expression<String>? date,
    Expression<String>? originalDate,
    Expression<int>? repeatWeekdays,
    Expression<int>? timeMinute,
    Expression<String>? startDate,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (difficulty != null) 'difficulty': difficulty,
      if (categoryId != null) 'category_id': categoryId,
      if (date != null) 'date': date,
      if (originalDate != null) 'original_date': originalDate,
      if (repeatWeekdays != null) 'repeat_weekdays': repeatWeekdays,
      if (timeMinute != null) 'time_minute': timeMinute,
      if (startDate != null) 'start_date': startDate,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  TodosCompanion copyWith({
    Value<int>? id,
    Value<TodoType>? type,
    Value<String>? title,
    Value<Difficulty>? difficulty,
    Value<String?>? categoryId,
    Value<String?>? date,
    Value<String?>? originalDate,
    Value<int?>? repeatWeekdays,
    Value<int?>? timeMinute,
    Value<String>? startDate,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
  }) {
    return TodosCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      difficulty: difficulty ?? this.difficulty,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      originalDate: originalDate ?? this.originalDate,
      repeatWeekdays: repeatWeekdays ?? this.repeatWeekdays,
      timeMinute: timeMinute ?? this.timeMinute,
      startDate: startDate ?? this.startDate,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $TodosTable.$convertertype.toSql(type.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(
        $TodosTable.$converterdifficulty.toSql(difficulty.value),
      );
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (originalDate.present) {
      map['original_date'] = Variable<String>(originalDate.value);
    }
    if (repeatWeekdays.present) {
      map['repeat_weekdays'] = Variable<int>(repeatWeekdays.value);
    }
    if (timeMinute.present) {
      map['time_minute'] = Variable<int>(timeMinute.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodosCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('difficulty: $difficulty, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('originalDate: $originalDate, ')
          ..write('repeatWeekdays: $repeatWeekdays, ')
          ..write('timeMinute: $timeMinute, ')
          ..write('startDate: $startDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $ChecklistItemsTable extends ChecklistItems
    with TableInfo<$ChecklistItemsTable, ChecklistItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChecklistItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _todoIdMeta = const VerificationMeta('todoId');
  @override
  late final GeneratedColumn<int> todoId = GeneratedColumn<int>(
    'todo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES todos (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedMeta = const VerificationMeta(
    'checked',
  );
  @override
  late final GeneratedColumn<bool> checked = GeneratedColumn<bool>(
    'checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("checked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, todoId, title, checked, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checklist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('todo_id')) {
      context.handle(
        _todoIdMeta,
        todoId.isAcceptableOrUnknown(data['todo_id']!, _todoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_todoIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('checked')) {
      context.handle(
        _checkedMeta,
        checked.isAcceptableOrUnknown(data['checked']!, _checkedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChecklistItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      todoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}todo_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      checked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}checked'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ChecklistItemsTable createAlias(String alias) {
    return $ChecklistItemsTable(attachedDatabase, alias);
  }
}

class ChecklistItem extends DataClass implements Insertable<ChecklistItem> {
  final int id;
  final int todoId;
  final String title;
  final bool checked;
  final int sortOrder;
  const ChecklistItem({
    required this.id,
    required this.todoId,
    required this.title,
    required this.checked,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['todo_id'] = Variable<int>(todoId);
    map['title'] = Variable<String>(title);
    map['checked'] = Variable<bool>(checked);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ChecklistItemsCompanion toCompanion(bool nullToAbsent) {
    return ChecklistItemsCompanion(
      id: Value(id),
      todoId: Value(todoId),
      title: Value(title),
      checked: Value(checked),
      sortOrder: Value(sortOrder),
    );
  }

  factory ChecklistItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistItem(
      id: serializer.fromJson<int>(json['id']),
      todoId: serializer.fromJson<int>(json['todoId']),
      title: serializer.fromJson<String>(json['title']),
      checked: serializer.fromJson<bool>(json['checked']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'todoId': serializer.toJson<int>(todoId),
      'title': serializer.toJson<String>(title),
      'checked': serializer.toJson<bool>(checked),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ChecklistItem copyWith({
    int? id,
    int? todoId,
    String? title,
    bool? checked,
    int? sortOrder,
  }) => ChecklistItem(
    id: id ?? this.id,
    todoId: todoId ?? this.todoId,
    title: title ?? this.title,
    checked: checked ?? this.checked,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ChecklistItem copyWithCompanion(ChecklistItemsCompanion data) {
    return ChecklistItem(
      id: data.id.present ? data.id.value : this.id,
      todoId: data.todoId.present ? data.todoId.value : this.todoId,
      title: data.title.present ? data.title.value : this.title,
      checked: data.checked.present ? data.checked.value : this.checked,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistItem(')
          ..write('id: $id, ')
          ..write('todoId: $todoId, ')
          ..write('title: $title, ')
          ..write('checked: $checked, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, todoId, title, checked, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistItem &&
          other.id == this.id &&
          other.todoId == this.todoId &&
          other.title == this.title &&
          other.checked == this.checked &&
          other.sortOrder == this.sortOrder);
}

class ChecklistItemsCompanion extends UpdateCompanion<ChecklistItem> {
  final Value<int> id;
  final Value<int> todoId;
  final Value<String> title;
  final Value<bool> checked;
  final Value<int> sortOrder;
  const ChecklistItemsCompanion({
    this.id = const Value.absent(),
    this.todoId = const Value.absent(),
    this.title = const Value.absent(),
    this.checked = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  ChecklistItemsCompanion.insert({
    this.id = const Value.absent(),
    required int todoId,
    required String title,
    this.checked = const Value.absent(),
    required int sortOrder,
  }) : todoId = Value(todoId),
       title = Value(title),
       sortOrder = Value(sortOrder);
  static Insertable<ChecklistItem> custom({
    Expression<int>? id,
    Expression<int>? todoId,
    Expression<String>? title,
    Expression<bool>? checked,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (todoId != null) 'todo_id': todoId,
      if (title != null) 'title': title,
      if (checked != null) 'checked': checked,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  ChecklistItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? todoId,
    Value<String>? title,
    Value<bool>? checked,
    Value<int>? sortOrder,
  }) {
    return ChecklistItemsCompanion(
      id: id ?? this.id,
      todoId: todoId ?? this.todoId,
      title: title ?? this.title,
      checked: checked ?? this.checked,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (todoId.present) {
      map['todo_id'] = Variable<int>(todoId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (checked.present) {
      map['checked'] = Variable<bool>(checked.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistItemsCompanion(')
          ..write('id: $id, ')
          ..write('todoId: $todoId, ')
          ..write('title: $title, ')
          ..write('checked: $checked, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $TodoOccurrencesTable extends TodoOccurrences
    with TableInfo<$TodoOccurrencesTable, TodoOccurrence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodoOccurrencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _todoIdMeta = const VerificationMeta('todoId');
  @override
  late final GeneratedColumn<int> todoId = GeneratedColumn<int>(
    'todo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES todos (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OccurrenceStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OccurrenceStatus>($TodoOccurrencesTable.$converterstatus);
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, todoId, date, status, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todo_occurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<TodoOccurrence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('todo_id')) {
      context.handle(
        _todoIdMeta,
        todoId.isAcceptableOrUnknown(data['todo_id']!, _todoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_todoIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {todoId, date},
  ];
  @override
  TodoOccurrence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodoOccurrence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      todoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}todo_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      status: $TodoOccurrencesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $TodoOccurrencesTable createAlias(String alias) {
    return $TodoOccurrencesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OccurrenceStatus, String, String> $converterstatus =
      const EnumNameConverter<OccurrenceStatus>(OccurrenceStatus.values);
}

class TodoOccurrence extends DataClass implements Insertable<TodoOccurrence> {
  final int id;
  final int todoId;
  final String date;
  final OccurrenceStatus status;
  final DateTime? completedAt;
  const TodoOccurrence({
    required this.id,
    required this.todoId,
    required this.date,
    required this.status,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['todo_id'] = Variable<int>(todoId);
    map['date'] = Variable<String>(date);
    {
      map['status'] = Variable<String>(
        $TodoOccurrencesTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  TodoOccurrencesCompanion toCompanion(bool nullToAbsent) {
    return TodoOccurrencesCompanion(
      id: Value(id),
      todoId: Value(todoId),
      date: Value(date),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory TodoOccurrence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodoOccurrence(
      id: serializer.fromJson<int>(json['id']),
      todoId: serializer.fromJson<int>(json['todoId']),
      date: serializer.fromJson<String>(json['date']),
      status: $TodoOccurrencesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'todoId': serializer.toJson<int>(todoId),
      'date': serializer.toJson<String>(date),
      'status': serializer.toJson<String>(
        $TodoOccurrencesTable.$converterstatus.toJson(status),
      ),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  TodoOccurrence copyWith({
    int? id,
    int? todoId,
    String? date,
    OccurrenceStatus? status,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => TodoOccurrence(
    id: id ?? this.id,
    todoId: todoId ?? this.todoId,
    date: date ?? this.date,
    status: status ?? this.status,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  TodoOccurrence copyWithCompanion(TodoOccurrencesCompanion data) {
    return TodoOccurrence(
      id: data.id.present ? data.id.value : this.id,
      todoId: data.todoId.present ? data.todoId.value : this.todoId,
      date: data.date.present ? data.date.value : this.date,
      status: data.status.present ? data.status.value : this.status,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodoOccurrence(')
          ..write('id: $id, ')
          ..write('todoId: $todoId, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, todoId, date, status, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodoOccurrence &&
          other.id == this.id &&
          other.todoId == this.todoId &&
          other.date == this.date &&
          other.status == this.status &&
          other.completedAt == this.completedAt);
}

class TodoOccurrencesCompanion extends UpdateCompanion<TodoOccurrence> {
  final Value<int> id;
  final Value<int> todoId;
  final Value<String> date;
  final Value<OccurrenceStatus> status;
  final Value<DateTime?> completedAt;
  const TodoOccurrencesCompanion({
    this.id = const Value.absent(),
    this.todoId = const Value.absent(),
    this.date = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  TodoOccurrencesCompanion.insert({
    this.id = const Value.absent(),
    required int todoId,
    required String date,
    required OccurrenceStatus status,
    this.completedAt = const Value.absent(),
  }) : todoId = Value(todoId),
       date = Value(date),
       status = Value(status);
  static Insertable<TodoOccurrence> custom({
    Expression<int>? id,
    Expression<int>? todoId,
    Expression<String>? date,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (todoId != null) 'todo_id': todoId,
      if (date != null) 'date': date,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  TodoOccurrencesCompanion copyWith({
    Value<int>? id,
    Value<int>? todoId,
    Value<String>? date,
    Value<OccurrenceStatus>? status,
    Value<DateTime?>? completedAt,
  }) {
    return TodoOccurrencesCompanion(
      id: id ?? this.id,
      todoId: todoId ?? this.todoId,
      date: date ?? this.date,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (todoId.present) {
      map['todo_id'] = Variable<int>(todoId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TodoOccurrencesTable.$converterstatus.toSql(status.value),
      );
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodoOccurrencesCompanion(')
          ..write('id: $id, ')
          ..write('todoId: $todoId, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $PointHistoryTable extends PointHistory
    with TableInfo<$PointHistoryTable, PointHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PointHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PointReason, String> reason =
      GeneratedColumn<String>(
        'reason',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PointReason>($PointHistoryTable.$converterreason);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<int> occurrenceId = GeneratedColumn<int>(
    'occurrence_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES todo_occurrences (id)',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<String> purchaseId = GeneratedColumn<String>(
    'purchase_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    reason,
    date,
    occurrenceId,
    itemId,
    createdAt,
    purchaseId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'point_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<PointHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PointHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PointHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      reason: $PointHistoryTable.$converterreason.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reason'],
        )!,
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurrence_id'],
      ),
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_id'],
      ),
    );
  }

  @override
  $PointHistoryTable createAlias(String alias) {
    return $PointHistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PointReason, String, String> $converterreason =
      const EnumNameConverter<PointReason>(PointReason.values);
}

class PointHistoryData extends DataClass
    implements Insertable<PointHistoryData> {
  final int id;
  final int amount;
  final PointReason reason;
  final String date;
  final int? occurrenceId;

  /// 먹이 id 또는 입양한 종 id.
  final String? itemId;
  final DateTime createdAt;

  /// 결제 번호 (v16, PRD 3.20). 산 포인트만 있다. 같은 번호는 한 번만 지급한다
  /// (지급할 때 트랜잭션 안에서 확인. SQLite는 칸을 추가하며 UNIQUE를 걸 수 없다).
  final String? purchaseId;
  const PointHistoryData({
    required this.id,
    required this.amount,
    required this.reason,
    required this.date,
    this.occurrenceId,
    this.itemId,
    required this.createdAt,
    this.purchaseId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    {
      map['reason'] = Variable<String>(
        $PointHistoryTable.$converterreason.toSql(reason),
      );
    }
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || occurrenceId != null) {
      map['occurrence_id'] = Variable<int>(occurrenceId);
    }
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<String>(itemId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || purchaseId != null) {
      map['purchase_id'] = Variable<String>(purchaseId);
    }
    return map;
  }

  PointHistoryCompanion toCompanion(bool nullToAbsent) {
    return PointHistoryCompanion(
      id: Value(id),
      amount: Value(amount),
      reason: Value(reason),
      date: Value(date),
      occurrenceId: occurrenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceId),
      itemId: itemId == null && nullToAbsent
          ? const Value.absent()
          : Value(itemId),
      createdAt: Value(createdAt),
      purchaseId: purchaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseId),
    );
  }

  factory PointHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PointHistoryData(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      reason: $PointHistoryTable.$converterreason.fromJson(
        serializer.fromJson<String>(json['reason']),
      ),
      date: serializer.fromJson<String>(json['date']),
      occurrenceId: serializer.fromJson<int?>(json['occurrenceId']),
      itemId: serializer.fromJson<String?>(json['itemId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      purchaseId: serializer.fromJson<String?>(json['purchaseId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'reason': serializer.toJson<String>(
        $PointHistoryTable.$converterreason.toJson(reason),
      ),
      'date': serializer.toJson<String>(date),
      'occurrenceId': serializer.toJson<int?>(occurrenceId),
      'itemId': serializer.toJson<String?>(itemId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'purchaseId': serializer.toJson<String?>(purchaseId),
    };
  }

  PointHistoryData copyWith({
    int? id,
    int? amount,
    PointReason? reason,
    String? date,
    Value<int?> occurrenceId = const Value.absent(),
    Value<String?> itemId = const Value.absent(),
    DateTime? createdAt,
    Value<String?> purchaseId = const Value.absent(),
  }) => PointHistoryData(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    reason: reason ?? this.reason,
    date: date ?? this.date,
    occurrenceId: occurrenceId.present ? occurrenceId.value : this.occurrenceId,
    itemId: itemId.present ? itemId.value : this.itemId,
    createdAt: createdAt ?? this.createdAt,
    purchaseId: purchaseId.present ? purchaseId.value : this.purchaseId,
  );
  PointHistoryData copyWithCompanion(PointHistoryCompanion data) {
    return PointHistoryData(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      date: data.date.present ? data.date.value : this.date,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PointHistoryData(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('date: $date, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('itemId: $itemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('purchaseId: $purchaseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    reason,
    date,
    occurrenceId,
    itemId,
    createdAt,
    purchaseId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PointHistoryData &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.date == this.date &&
          other.occurrenceId == this.occurrenceId &&
          other.itemId == this.itemId &&
          other.createdAt == this.createdAt &&
          other.purchaseId == this.purchaseId);
}

class PointHistoryCompanion extends UpdateCompanion<PointHistoryData> {
  final Value<int> id;
  final Value<int> amount;
  final Value<PointReason> reason;
  final Value<String> date;
  final Value<int?> occurrenceId;
  final Value<String?> itemId;
  final Value<DateTime> createdAt;
  final Value<String?> purchaseId;
  const PointHistoryCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.date = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.purchaseId = const Value.absent(),
  });
  PointHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required PointReason reason,
    required String date,
    this.occurrenceId = const Value.absent(),
    this.itemId = const Value.absent(),
    required DateTime createdAt,
    this.purchaseId = const Value.absent(),
  }) : amount = Value(amount),
       reason = Value(reason),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<PointHistoryData> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<String>? reason,
    Expression<String>? date,
    Expression<int>? occurrenceId,
    Expression<String>? itemId,
    Expression<DateTime>? createdAt,
    Expression<String>? purchaseId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (date != null) 'date': date,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (itemId != null) 'item_id': itemId,
      if (createdAt != null) 'created_at': createdAt,
      if (purchaseId != null) 'purchase_id': purchaseId,
    });
  }

  PointHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<PointReason>? reason,
    Value<String>? date,
    Value<int?>? occurrenceId,
    Value<String?>? itemId,
    Value<DateTime>? createdAt,
    Value<String?>? purchaseId,
  }) {
    return PointHistoryCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      date: date ?? this.date,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      itemId: itemId ?? this.itemId,
      createdAt: createdAt ?? this.createdAt,
      purchaseId: purchaseId ?? this.purchaseId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(
        $PointHistoryTable.$converterreason.toSql(reason.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<int>(occurrenceId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<String>(purchaseId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PointHistoryCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('date: $date, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('itemId: $itemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('purchaseId: $purchaseId')
          ..write(')'))
        .toString();
  }
}

class $PetsTable extends Pets with TableInfo<$PetsTable, Pet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<String> speciesId = GeneratedColumn<String>(
    'species_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<int> stage = GeneratedColumn<int>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _expMeta = const VerificationMeta('exp');
  @override
  late final GeneratedColumn<int> exp = GeneratedColumn<int>(
    'exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hungerMeta = const VerificationMeta('hunger');
  @override
  late final GeneratedColumn<int> hunger = GeneratedColumn<int>(
    'hunger',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUpdatedAtMeta = const VerificationMeta(
    'lastUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUpdatedAt =
      GeneratedColumn<DateTime>(
        'last_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _tapCountMeta = const VerificationMeta(
    'tapCount',
  );
  @override
  late final GeneratedColumn<int> tapCount = GeneratedColumn<int>(
    'tap_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tapDateMeta = const VerificationMeta(
    'tapDate',
  );
  @override
  late final GeneratedColumn<String> tapDate = GeneratedColumn<String>(
    'tap_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastTapGainAtMeta = const VerificationMeta(
    'lastTapGainAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastTapGainAt =
      GeneratedColumn<DateTime>(
        'last_tap_gain_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _favoriteFoodIdMeta = const VerificationMeta(
    'favoriteFoodId',
  );
  @override
  late final GeneratedColumn<String> favoriteFoodId = GeneratedColumn<String>(
    'favorite_food_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoriteBackgroundIdMeta =
      const VerificationMeta('favoriteBackgroundId');
  @override
  late final GeneratedColumn<String> favoriteBackgroundId =
      GeneratedColumn<String>(
        'favorite_background_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _favoriteFoodKnownMeta = const VerificationMeta(
    'favoriteFoodKnown',
  );
  @override
  late final GeneratedColumn<bool> favoriteFoodKnown = GeneratedColumn<bool>(
    'favorite_food_known',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite_food_known" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _favoriteBackgroundKnownMeta =
      const VerificationMeta('favoriteBackgroundKnown');
  @override
  late final GeneratedColumn<bool> favoriteBackgroundKnown =
      GeneratedColumn<bool>(
        'favorite_background_known',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("favorite_background_known" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _skinIdMeta = const VerificationMeta('skinId');
  @override
  late final GeneratedColumn<String> skinId = GeneratedColumn<String>(
    'skin_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personalityMeta = const VerificationMeta(
    'personality',
  );
  @override
  late final GeneratedColumn<String> personality = GeneratedColumn<String>(
    'personality',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoriteCategoryIdMeta =
      const VerificationMeta('favoriteCategoryId');
  @override
  late final GeneratedColumn<String> favoriteCategoryId =
      GeneratedColumn<String>(
        'favorite_category_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _favoriteCategoryKnownMeta =
      const VerificationMeta('favoriteCategoryKnown');
  @override
  late final GeneratedColumn<bool> favoriteCategoryKnown =
      GeneratedColumn<bool>(
        'favorite_category_known',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("favorite_category_known" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _affectionDateMeta = const VerificationMeta(
    'affectionDate',
  );
  @override
  late final GeneratedColumn<String> affectionDate = GeneratedColumn<String>(
    'affection_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foodAffectionTodayMeta =
      const VerificationMeta('foodAffectionToday');
  @override
  late final GeneratedColumn<int> foodAffectionToday = GeneratedColumn<int>(
    'food_affection_today',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _todoAffectionTodayMeta =
      const VerificationMeta('todoAffectionToday');
  @override
  late final GeneratedColumn<int> todoAffectionToday = GeneratedColumn<int>(
    'todo_affection_today',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lifeTimeMeta = const VerificationMeta(
    'lifeTime',
  );
  @override
  late final GeneratedColumn<String> lifeTime = GeneratedColumn<String>(
    'life_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lifeTimeChangedOnMeta = const VerificationMeta(
    'lifeTimeChangedOn',
  );
  @override
  late final GeneratedColumn<String> lifeTimeChangedOn =
      GeneratedColumn<String>(
        'life_time_changed_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _accessoryIdMeta = const VerificationMeta(
    'accessoryId',
  );
  @override
  late final GeneratedColumn<String> accessoryId = GeneratedColumn<String>(
    'accessory_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cardFrameIdMeta = const VerificationMeta(
    'cardFrameId',
  );
  @override
  late final GeneratedColumn<String> cardFrameId = GeneratedColumn<String>(
    'card_frame_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trailIdMeta = const VerificationMeta(
    'trailId',
  );
  @override
  late final GeneratedColumn<String> trailId = GeneratedColumn<String>(
    'trail_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _auraIdMeta = const VerificationMeta('auraId');
  @override
  late final GeneratedColumn<String> auraId = GeneratedColumn<String>(
    'aura_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bubbleIdMeta = const VerificationMeta(
    'bubbleId',
  );
  @override
  late final GeneratedColumn<String> bubbleId = GeneratedColumn<String>(
    'bubble_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bedPropIdMeta = const VerificationMeta(
    'bedPropId',
  );
  @override
  late final GeneratedColumn<String> bedPropId = GeneratedColumn<String>(
    'bed_prop_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    speciesId,
    name,
    stage,
    exp,
    mood,
    hunger,
    lastUpdatedAt,
    tapCount,
    tapDate,
    lastTapGainAt,
    favoriteFoodId,
    favoriteBackgroundId,
    favoriteFoodKnown,
    favoriteBackgroundKnown,
    skinId,
    personality,
    favoriteCategoryId,
    favoriteCategoryKnown,
    affectionDate,
    foodAffectionToday,
    todoAffectionToday,
    lifeTime,
    lifeTimeChangedOn,
    accessoryId,
    cardFrameId,
    trailId,
    auraId,
    bubbleId,
    bedPropId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    }
    if (data.containsKey('exp')) {
      context.handle(
        _expMeta,
        exp.isAcceptableOrUnknown(data['exp']!, _expMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    } else if (isInserting) {
      context.missing(_moodMeta);
    }
    if (data.containsKey('hunger')) {
      context.handle(
        _hungerMeta,
        hunger.isAcceptableOrUnknown(data['hunger']!, _hungerMeta),
      );
    } else if (isInserting) {
      context.missing(_hungerMeta);
    }
    if (data.containsKey('last_updated_at')) {
      context.handle(
        _lastUpdatedAtMeta,
        lastUpdatedAt.isAcceptableOrUnknown(
          data['last_updated_at']!,
          _lastUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUpdatedAtMeta);
    }
    if (data.containsKey('tap_count')) {
      context.handle(
        _tapCountMeta,
        tapCount.isAcceptableOrUnknown(data['tap_count']!, _tapCountMeta),
      );
    }
    if (data.containsKey('tap_date')) {
      context.handle(
        _tapDateMeta,
        tapDate.isAcceptableOrUnknown(data['tap_date']!, _tapDateMeta),
      );
    }
    if (data.containsKey('last_tap_gain_at')) {
      context.handle(
        _lastTapGainAtMeta,
        lastTapGainAt.isAcceptableOrUnknown(
          data['last_tap_gain_at']!,
          _lastTapGainAtMeta,
        ),
      );
    }
    if (data.containsKey('favorite_food_id')) {
      context.handle(
        _favoriteFoodIdMeta,
        favoriteFoodId.isAcceptableOrUnknown(
          data['favorite_food_id']!,
          _favoriteFoodIdMeta,
        ),
      );
    }
    if (data.containsKey('favorite_background_id')) {
      context.handle(
        _favoriteBackgroundIdMeta,
        favoriteBackgroundId.isAcceptableOrUnknown(
          data['favorite_background_id']!,
          _favoriteBackgroundIdMeta,
        ),
      );
    }
    if (data.containsKey('favorite_food_known')) {
      context.handle(
        _favoriteFoodKnownMeta,
        favoriteFoodKnown.isAcceptableOrUnknown(
          data['favorite_food_known']!,
          _favoriteFoodKnownMeta,
        ),
      );
    }
    if (data.containsKey('favorite_background_known')) {
      context.handle(
        _favoriteBackgroundKnownMeta,
        favoriteBackgroundKnown.isAcceptableOrUnknown(
          data['favorite_background_known']!,
          _favoriteBackgroundKnownMeta,
        ),
      );
    }
    if (data.containsKey('skin_id')) {
      context.handle(
        _skinIdMeta,
        skinId.isAcceptableOrUnknown(data['skin_id']!, _skinIdMeta),
      );
    }
    if (data.containsKey('personality')) {
      context.handle(
        _personalityMeta,
        personality.isAcceptableOrUnknown(
          data['personality']!,
          _personalityMeta,
        ),
      );
    }
    if (data.containsKey('favorite_category_id')) {
      context.handle(
        _favoriteCategoryIdMeta,
        favoriteCategoryId.isAcceptableOrUnknown(
          data['favorite_category_id']!,
          _favoriteCategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('favorite_category_known')) {
      context.handle(
        _favoriteCategoryKnownMeta,
        favoriteCategoryKnown.isAcceptableOrUnknown(
          data['favorite_category_known']!,
          _favoriteCategoryKnownMeta,
        ),
      );
    }
    if (data.containsKey('affection_date')) {
      context.handle(
        _affectionDateMeta,
        affectionDate.isAcceptableOrUnknown(
          data['affection_date']!,
          _affectionDateMeta,
        ),
      );
    }
    if (data.containsKey('food_affection_today')) {
      context.handle(
        _foodAffectionTodayMeta,
        foodAffectionToday.isAcceptableOrUnknown(
          data['food_affection_today']!,
          _foodAffectionTodayMeta,
        ),
      );
    }
    if (data.containsKey('todo_affection_today')) {
      context.handle(
        _todoAffectionTodayMeta,
        todoAffectionToday.isAcceptableOrUnknown(
          data['todo_affection_today']!,
          _todoAffectionTodayMeta,
        ),
      );
    }
    if (data.containsKey('life_time')) {
      context.handle(
        _lifeTimeMeta,
        lifeTime.isAcceptableOrUnknown(data['life_time']!, _lifeTimeMeta),
      );
    }
    if (data.containsKey('life_time_changed_on')) {
      context.handle(
        _lifeTimeChangedOnMeta,
        lifeTimeChangedOn.isAcceptableOrUnknown(
          data['life_time_changed_on']!,
          _lifeTimeChangedOnMeta,
        ),
      );
    }
    if (data.containsKey('accessory_id')) {
      context.handle(
        _accessoryIdMeta,
        accessoryId.isAcceptableOrUnknown(
          data['accessory_id']!,
          _accessoryIdMeta,
        ),
      );
    }
    if (data.containsKey('card_frame_id')) {
      context.handle(
        _cardFrameIdMeta,
        cardFrameId.isAcceptableOrUnknown(
          data['card_frame_id']!,
          _cardFrameIdMeta,
        ),
      );
    }
    if (data.containsKey('trail_id')) {
      context.handle(
        _trailIdMeta,
        trailId.isAcceptableOrUnknown(data['trail_id']!, _trailIdMeta),
      );
    }
    if (data.containsKey('aura_id')) {
      context.handle(
        _auraIdMeta,
        auraId.isAcceptableOrUnknown(data['aura_id']!, _auraIdMeta),
      );
    }
    if (data.containsKey('bubble_id')) {
      context.handle(
        _bubbleIdMeta,
        bubbleId.isAcceptableOrUnknown(data['bubble_id']!, _bubbleIdMeta),
      );
    }
    if (data.containsKey('bed_prop_id')) {
      context.handle(
        _bedPropIdMeta,
        bedPropId.isAcceptableOrUnknown(data['bed_prop_id']!, _bedPropIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stage'],
      )!,
      exp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exp'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      )!,
      hunger: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hunger'],
      )!,
      lastUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_updated_at'],
      )!,
      tapCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tap_count'],
      )!,
      tapDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tap_date'],
      ),
      lastTapGainAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_tap_gain_at'],
      ),
      favoriteFoodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}favorite_food_id'],
      ),
      favoriteBackgroundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}favorite_background_id'],
      ),
      favoriteFoodKnown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite_food_known'],
      )!,
      favoriteBackgroundKnown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite_background_known'],
      )!,
      skinId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skin_id'],
      ),
      personality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personality'],
      ),
      favoriteCategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}favorite_category_id'],
      ),
      favoriteCategoryKnown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite_category_known'],
      )!,
      affectionDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}affection_date'],
      ),
      foodAffectionToday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_affection_today'],
      )!,
      todoAffectionToday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}todo_affection_today'],
      )!,
      lifeTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}life_time'],
      ),
      lifeTimeChangedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}life_time_changed_on'],
      ),
      accessoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accessory_id'],
      ),
      cardFrameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_frame_id'],
      ),
      trailId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trail_id'],
      ),
      auraId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aura_id'],
      ),
      bubbleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bubble_id'],
      ),
      bedPropId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bed_prop_id'],
      ),
    );
  }

  @override
  $PetsTable createAlias(String alias) {
    return $PetsTable(attachedDatabase, alias);
  }
}

class Pet extends DataClass implements Insertable<Pet> {
  final int id;
  final String speciesId;
  final String name;
  final int stage;
  final int exp;
  final int mood;
  final int hunger;
  final DateTime lastUpdatedAt;
  final int tapCount;
  final String? tapDate;

  /// 마지막으로 탭 보상(기분·애정도)을 받은 시각 (v4). 1시간 쿨타임 기준.
  final DateTime? lastTapGainAt;

  /// 좋아하는 먹이 등급 id (basic·snack·special).
  final String? favoriteFoodId;

  /// 좋아하는 배경 id (기본 방 포함).
  final String? favoriteBackgroundId;

  /// 좋아하는 먹이·배경을 사용자가 알게 됐는지.
  final bool favoriteFoodKnown;
  final bool favoriteBackgroundKnown;

  /// 입은 색상 id (v9, PRD 3.8). 비어 있으면 기본색.
  final String? skinId;

  /// 성격 id (v13, PRD 3.18): active·calm·shy. 비어 있으면 처음 읽을 때 무작위로 정한다.
  final String? personality;

  /// 좋아하는 할일 카테고리 id (v15, PRD 3.12). 비어 있으면 처음 읽을 때 무작위로 정한다.
  final String? favoriteCategoryId;

  /// 좋아하는 할일 카테고리를 알게 됐는지 (v15).
  final bool favoriteCategoryKnown;

  /// 아래 두 합계의 날짜 (현지 'yyyy-MM-dd').
  final String? affectionDate;

  /// 그날 먹이로 오른 애정도 합계 (하루 최대 +20).
  final int foodAffectionToday;

  /// 그날 할 일 완료로 오른 애정도 합계 (하루 최대 +10).
  final int todoAffectionToday;

  /// 생활 시간대 id (v17, PRD 3.26). 비어 있으면 계열 처음 시간대.
  final String? lifeTime;

  /// 생활 시간대가 마지막으로 바뀐 날 (현지 'yyyy-MM-dd'). 바뀐 적 없으면 비어 있음.
  final String? lifeTimeChangedOn;

  /// 입은 액세서리 id (v20). 2026-12-23 액세서리를 빼서 더 쓰지 않는다(데이터가 사라지지
  /// 않게 칸은 남김, 산 것은 돌려줌).
  final String? accessoryId;

  /// 고른 내 펫 카드 테두리 id (v20, PRD 3.25). 비어 있으면 기본(우정 Lv2부터 금빛).
  final String? cardFrameId;

  /// 펫 꾸밈 (v21, PRD 3.27): 걸음 자국·주변 반짝임·생각 풍선 id. 비어 있으면 없음(풍선은 기본).
  final String? trailId;
  final String? auraId;
  final String? bubbleId;

  /// 전용 자리로 고른 소품 id (v21). 졸릴 때 이 소품 위에서 잔다. 비어 있으면 없음.
  final String? bedPropId;
  const Pet({
    required this.id,
    required this.speciesId,
    required this.name,
    required this.stage,
    required this.exp,
    required this.mood,
    required this.hunger,
    required this.lastUpdatedAt,
    required this.tapCount,
    this.tapDate,
    this.lastTapGainAt,
    this.favoriteFoodId,
    this.favoriteBackgroundId,
    required this.favoriteFoodKnown,
    required this.favoriteBackgroundKnown,
    this.skinId,
    this.personality,
    this.favoriteCategoryId,
    required this.favoriteCategoryKnown,
    this.affectionDate,
    required this.foodAffectionToday,
    required this.todoAffectionToday,
    this.lifeTime,
    this.lifeTimeChangedOn,
    this.accessoryId,
    this.cardFrameId,
    this.trailId,
    this.auraId,
    this.bubbleId,
    this.bedPropId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['species_id'] = Variable<String>(speciesId);
    map['name'] = Variable<String>(name);
    map['stage'] = Variable<int>(stage);
    map['exp'] = Variable<int>(exp);
    map['mood'] = Variable<int>(mood);
    map['hunger'] = Variable<int>(hunger);
    map['last_updated_at'] = Variable<DateTime>(lastUpdatedAt);
    map['tap_count'] = Variable<int>(tapCount);
    if (!nullToAbsent || tapDate != null) {
      map['tap_date'] = Variable<String>(tapDate);
    }
    if (!nullToAbsent || lastTapGainAt != null) {
      map['last_tap_gain_at'] = Variable<DateTime>(lastTapGainAt);
    }
    if (!nullToAbsent || favoriteFoodId != null) {
      map['favorite_food_id'] = Variable<String>(favoriteFoodId);
    }
    if (!nullToAbsent || favoriteBackgroundId != null) {
      map['favorite_background_id'] = Variable<String>(favoriteBackgroundId);
    }
    map['favorite_food_known'] = Variable<bool>(favoriteFoodKnown);
    map['favorite_background_known'] = Variable<bool>(favoriteBackgroundKnown);
    if (!nullToAbsent || skinId != null) {
      map['skin_id'] = Variable<String>(skinId);
    }
    if (!nullToAbsent || personality != null) {
      map['personality'] = Variable<String>(personality);
    }
    if (!nullToAbsent || favoriteCategoryId != null) {
      map['favorite_category_id'] = Variable<String>(favoriteCategoryId);
    }
    map['favorite_category_known'] = Variable<bool>(favoriteCategoryKnown);
    if (!nullToAbsent || affectionDate != null) {
      map['affection_date'] = Variable<String>(affectionDate);
    }
    map['food_affection_today'] = Variable<int>(foodAffectionToday);
    map['todo_affection_today'] = Variable<int>(todoAffectionToday);
    if (!nullToAbsent || lifeTime != null) {
      map['life_time'] = Variable<String>(lifeTime);
    }
    if (!nullToAbsent || lifeTimeChangedOn != null) {
      map['life_time_changed_on'] = Variable<String>(lifeTimeChangedOn);
    }
    if (!nullToAbsent || accessoryId != null) {
      map['accessory_id'] = Variable<String>(accessoryId);
    }
    if (!nullToAbsent || cardFrameId != null) {
      map['card_frame_id'] = Variable<String>(cardFrameId);
    }
    if (!nullToAbsent || trailId != null) {
      map['trail_id'] = Variable<String>(trailId);
    }
    if (!nullToAbsent || auraId != null) {
      map['aura_id'] = Variable<String>(auraId);
    }
    if (!nullToAbsent || bubbleId != null) {
      map['bubble_id'] = Variable<String>(bubbleId);
    }
    if (!nullToAbsent || bedPropId != null) {
      map['bed_prop_id'] = Variable<String>(bedPropId);
    }
    return map;
  }

  PetsCompanion toCompanion(bool nullToAbsent) {
    return PetsCompanion(
      id: Value(id),
      speciesId: Value(speciesId),
      name: Value(name),
      stage: Value(stage),
      exp: Value(exp),
      mood: Value(mood),
      hunger: Value(hunger),
      lastUpdatedAt: Value(lastUpdatedAt),
      tapCount: Value(tapCount),
      tapDate: tapDate == null && nullToAbsent
          ? const Value.absent()
          : Value(tapDate),
      lastTapGainAt: lastTapGainAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastTapGainAt),
      favoriteFoodId: favoriteFoodId == null && nullToAbsent
          ? const Value.absent()
          : Value(favoriteFoodId),
      favoriteBackgroundId: favoriteBackgroundId == null && nullToAbsent
          ? const Value.absent()
          : Value(favoriteBackgroundId),
      favoriteFoodKnown: Value(favoriteFoodKnown),
      favoriteBackgroundKnown: Value(favoriteBackgroundKnown),
      skinId: skinId == null && nullToAbsent
          ? const Value.absent()
          : Value(skinId),
      personality: personality == null && nullToAbsent
          ? const Value.absent()
          : Value(personality),
      favoriteCategoryId: favoriteCategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(favoriteCategoryId),
      favoriteCategoryKnown: Value(favoriteCategoryKnown),
      affectionDate: affectionDate == null && nullToAbsent
          ? const Value.absent()
          : Value(affectionDate),
      foodAffectionToday: Value(foodAffectionToday),
      todoAffectionToday: Value(todoAffectionToday),
      lifeTime: lifeTime == null && nullToAbsent
          ? const Value.absent()
          : Value(lifeTime),
      lifeTimeChangedOn: lifeTimeChangedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(lifeTimeChangedOn),
      accessoryId: accessoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(accessoryId),
      cardFrameId: cardFrameId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardFrameId),
      trailId: trailId == null && nullToAbsent
          ? const Value.absent()
          : Value(trailId),
      auraId: auraId == null && nullToAbsent
          ? const Value.absent()
          : Value(auraId),
      bubbleId: bubbleId == null && nullToAbsent
          ? const Value.absent()
          : Value(bubbleId),
      bedPropId: bedPropId == null && nullToAbsent
          ? const Value.absent()
          : Value(bedPropId),
    );
  }

  factory Pet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pet(
      id: serializer.fromJson<int>(json['id']),
      speciesId: serializer.fromJson<String>(json['speciesId']),
      name: serializer.fromJson<String>(json['name']),
      stage: serializer.fromJson<int>(json['stage']),
      exp: serializer.fromJson<int>(json['exp']),
      mood: serializer.fromJson<int>(json['mood']),
      hunger: serializer.fromJson<int>(json['hunger']),
      lastUpdatedAt: serializer.fromJson<DateTime>(json['lastUpdatedAt']),
      tapCount: serializer.fromJson<int>(json['tapCount']),
      tapDate: serializer.fromJson<String?>(json['tapDate']),
      lastTapGainAt: serializer.fromJson<DateTime?>(json['lastTapGainAt']),
      favoriteFoodId: serializer.fromJson<String?>(json['favoriteFoodId']),
      favoriteBackgroundId: serializer.fromJson<String?>(
        json['favoriteBackgroundId'],
      ),
      favoriteFoodKnown: serializer.fromJson<bool>(json['favoriteFoodKnown']),
      favoriteBackgroundKnown: serializer.fromJson<bool>(
        json['favoriteBackgroundKnown'],
      ),
      skinId: serializer.fromJson<String?>(json['skinId']),
      personality: serializer.fromJson<String?>(json['personality']),
      favoriteCategoryId: serializer.fromJson<String?>(
        json['favoriteCategoryId'],
      ),
      favoriteCategoryKnown: serializer.fromJson<bool>(
        json['favoriteCategoryKnown'],
      ),
      affectionDate: serializer.fromJson<String?>(json['affectionDate']),
      foodAffectionToday: serializer.fromJson<int>(json['foodAffectionToday']),
      todoAffectionToday: serializer.fromJson<int>(json['todoAffectionToday']),
      lifeTime: serializer.fromJson<String?>(json['lifeTime']),
      lifeTimeChangedOn: serializer.fromJson<String?>(
        json['lifeTimeChangedOn'],
      ),
      accessoryId: serializer.fromJson<String?>(json['accessoryId']),
      cardFrameId: serializer.fromJson<String?>(json['cardFrameId']),
      trailId: serializer.fromJson<String?>(json['trailId']),
      auraId: serializer.fromJson<String?>(json['auraId']),
      bubbleId: serializer.fromJson<String?>(json['bubbleId']),
      bedPropId: serializer.fromJson<String?>(json['bedPropId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'speciesId': serializer.toJson<String>(speciesId),
      'name': serializer.toJson<String>(name),
      'stage': serializer.toJson<int>(stage),
      'exp': serializer.toJson<int>(exp),
      'mood': serializer.toJson<int>(mood),
      'hunger': serializer.toJson<int>(hunger),
      'lastUpdatedAt': serializer.toJson<DateTime>(lastUpdatedAt),
      'tapCount': serializer.toJson<int>(tapCount),
      'tapDate': serializer.toJson<String?>(tapDate),
      'lastTapGainAt': serializer.toJson<DateTime?>(lastTapGainAt),
      'favoriteFoodId': serializer.toJson<String?>(favoriteFoodId),
      'favoriteBackgroundId': serializer.toJson<String?>(favoriteBackgroundId),
      'favoriteFoodKnown': serializer.toJson<bool>(favoriteFoodKnown),
      'favoriteBackgroundKnown': serializer.toJson<bool>(
        favoriteBackgroundKnown,
      ),
      'skinId': serializer.toJson<String?>(skinId),
      'personality': serializer.toJson<String?>(personality),
      'favoriteCategoryId': serializer.toJson<String?>(favoriteCategoryId),
      'favoriteCategoryKnown': serializer.toJson<bool>(favoriteCategoryKnown),
      'affectionDate': serializer.toJson<String?>(affectionDate),
      'foodAffectionToday': serializer.toJson<int>(foodAffectionToday),
      'todoAffectionToday': serializer.toJson<int>(todoAffectionToday),
      'lifeTime': serializer.toJson<String?>(lifeTime),
      'lifeTimeChangedOn': serializer.toJson<String?>(lifeTimeChangedOn),
      'accessoryId': serializer.toJson<String?>(accessoryId),
      'cardFrameId': serializer.toJson<String?>(cardFrameId),
      'trailId': serializer.toJson<String?>(trailId),
      'auraId': serializer.toJson<String?>(auraId),
      'bubbleId': serializer.toJson<String?>(bubbleId),
      'bedPropId': serializer.toJson<String?>(bedPropId),
    };
  }

  Pet copyWith({
    int? id,
    String? speciesId,
    String? name,
    int? stage,
    int? exp,
    int? mood,
    int? hunger,
    DateTime? lastUpdatedAt,
    int? tapCount,
    Value<String?> tapDate = const Value.absent(),
    Value<DateTime?> lastTapGainAt = const Value.absent(),
    Value<String?> favoriteFoodId = const Value.absent(),
    Value<String?> favoriteBackgroundId = const Value.absent(),
    bool? favoriteFoodKnown,
    bool? favoriteBackgroundKnown,
    Value<String?> skinId = const Value.absent(),
    Value<String?> personality = const Value.absent(),
    Value<String?> favoriteCategoryId = const Value.absent(),
    bool? favoriteCategoryKnown,
    Value<String?> affectionDate = const Value.absent(),
    int? foodAffectionToday,
    int? todoAffectionToday,
    Value<String?> lifeTime = const Value.absent(),
    Value<String?> lifeTimeChangedOn = const Value.absent(),
    Value<String?> accessoryId = const Value.absent(),
    Value<String?> cardFrameId = const Value.absent(),
    Value<String?> trailId = const Value.absent(),
    Value<String?> auraId = const Value.absent(),
    Value<String?> bubbleId = const Value.absent(),
    Value<String?> bedPropId = const Value.absent(),
  }) => Pet(
    id: id ?? this.id,
    speciesId: speciesId ?? this.speciesId,
    name: name ?? this.name,
    stage: stage ?? this.stage,
    exp: exp ?? this.exp,
    mood: mood ?? this.mood,
    hunger: hunger ?? this.hunger,
    lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    tapCount: tapCount ?? this.tapCount,
    tapDate: tapDate.present ? tapDate.value : this.tapDate,
    lastTapGainAt: lastTapGainAt.present
        ? lastTapGainAt.value
        : this.lastTapGainAt,
    favoriteFoodId: favoriteFoodId.present
        ? favoriteFoodId.value
        : this.favoriteFoodId,
    favoriteBackgroundId: favoriteBackgroundId.present
        ? favoriteBackgroundId.value
        : this.favoriteBackgroundId,
    favoriteFoodKnown: favoriteFoodKnown ?? this.favoriteFoodKnown,
    favoriteBackgroundKnown:
        favoriteBackgroundKnown ?? this.favoriteBackgroundKnown,
    skinId: skinId.present ? skinId.value : this.skinId,
    personality: personality.present ? personality.value : this.personality,
    favoriteCategoryId: favoriteCategoryId.present
        ? favoriteCategoryId.value
        : this.favoriteCategoryId,
    favoriteCategoryKnown: favoriteCategoryKnown ?? this.favoriteCategoryKnown,
    affectionDate: affectionDate.present
        ? affectionDate.value
        : this.affectionDate,
    foodAffectionToday: foodAffectionToday ?? this.foodAffectionToday,
    todoAffectionToday: todoAffectionToday ?? this.todoAffectionToday,
    lifeTime: lifeTime.present ? lifeTime.value : this.lifeTime,
    lifeTimeChangedOn: lifeTimeChangedOn.present
        ? lifeTimeChangedOn.value
        : this.lifeTimeChangedOn,
    accessoryId: accessoryId.present ? accessoryId.value : this.accessoryId,
    cardFrameId: cardFrameId.present ? cardFrameId.value : this.cardFrameId,
    trailId: trailId.present ? trailId.value : this.trailId,
    auraId: auraId.present ? auraId.value : this.auraId,
    bubbleId: bubbleId.present ? bubbleId.value : this.bubbleId,
    bedPropId: bedPropId.present ? bedPropId.value : this.bedPropId,
  );
  Pet copyWithCompanion(PetsCompanion data) {
    return Pet(
      id: data.id.present ? data.id.value : this.id,
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      name: data.name.present ? data.name.value : this.name,
      stage: data.stage.present ? data.stage.value : this.stage,
      exp: data.exp.present ? data.exp.value : this.exp,
      mood: data.mood.present ? data.mood.value : this.mood,
      hunger: data.hunger.present ? data.hunger.value : this.hunger,
      lastUpdatedAt: data.lastUpdatedAt.present
          ? data.lastUpdatedAt.value
          : this.lastUpdatedAt,
      tapCount: data.tapCount.present ? data.tapCount.value : this.tapCount,
      tapDate: data.tapDate.present ? data.tapDate.value : this.tapDate,
      lastTapGainAt: data.lastTapGainAt.present
          ? data.lastTapGainAt.value
          : this.lastTapGainAt,
      favoriteFoodId: data.favoriteFoodId.present
          ? data.favoriteFoodId.value
          : this.favoriteFoodId,
      favoriteBackgroundId: data.favoriteBackgroundId.present
          ? data.favoriteBackgroundId.value
          : this.favoriteBackgroundId,
      favoriteFoodKnown: data.favoriteFoodKnown.present
          ? data.favoriteFoodKnown.value
          : this.favoriteFoodKnown,
      favoriteBackgroundKnown: data.favoriteBackgroundKnown.present
          ? data.favoriteBackgroundKnown.value
          : this.favoriteBackgroundKnown,
      skinId: data.skinId.present ? data.skinId.value : this.skinId,
      personality: data.personality.present
          ? data.personality.value
          : this.personality,
      favoriteCategoryId: data.favoriteCategoryId.present
          ? data.favoriteCategoryId.value
          : this.favoriteCategoryId,
      favoriteCategoryKnown: data.favoriteCategoryKnown.present
          ? data.favoriteCategoryKnown.value
          : this.favoriteCategoryKnown,
      affectionDate: data.affectionDate.present
          ? data.affectionDate.value
          : this.affectionDate,
      foodAffectionToday: data.foodAffectionToday.present
          ? data.foodAffectionToday.value
          : this.foodAffectionToday,
      todoAffectionToday: data.todoAffectionToday.present
          ? data.todoAffectionToday.value
          : this.todoAffectionToday,
      lifeTime: data.lifeTime.present ? data.lifeTime.value : this.lifeTime,
      lifeTimeChangedOn: data.lifeTimeChangedOn.present
          ? data.lifeTimeChangedOn.value
          : this.lifeTimeChangedOn,
      accessoryId: data.accessoryId.present
          ? data.accessoryId.value
          : this.accessoryId,
      cardFrameId: data.cardFrameId.present
          ? data.cardFrameId.value
          : this.cardFrameId,
      trailId: data.trailId.present ? data.trailId.value : this.trailId,
      auraId: data.auraId.present ? data.auraId.value : this.auraId,
      bubbleId: data.bubbleId.present ? data.bubbleId.value : this.bubbleId,
      bedPropId: data.bedPropId.present ? data.bedPropId.value : this.bedPropId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pet(')
          ..write('id: $id, ')
          ..write('speciesId: $speciesId, ')
          ..write('name: $name, ')
          ..write('stage: $stage, ')
          ..write('exp: $exp, ')
          ..write('mood: $mood, ')
          ..write('hunger: $hunger, ')
          ..write('lastUpdatedAt: $lastUpdatedAt, ')
          ..write('tapCount: $tapCount, ')
          ..write('tapDate: $tapDate, ')
          ..write('lastTapGainAt: $lastTapGainAt, ')
          ..write('favoriteFoodId: $favoriteFoodId, ')
          ..write('favoriteBackgroundId: $favoriteBackgroundId, ')
          ..write('favoriteFoodKnown: $favoriteFoodKnown, ')
          ..write('favoriteBackgroundKnown: $favoriteBackgroundKnown, ')
          ..write('skinId: $skinId, ')
          ..write('personality: $personality, ')
          ..write('favoriteCategoryId: $favoriteCategoryId, ')
          ..write('favoriteCategoryKnown: $favoriteCategoryKnown, ')
          ..write('affectionDate: $affectionDate, ')
          ..write('foodAffectionToday: $foodAffectionToday, ')
          ..write('todoAffectionToday: $todoAffectionToday, ')
          ..write('lifeTime: $lifeTime, ')
          ..write('lifeTimeChangedOn: $lifeTimeChangedOn, ')
          ..write('accessoryId: $accessoryId, ')
          ..write('cardFrameId: $cardFrameId, ')
          ..write('trailId: $trailId, ')
          ..write('auraId: $auraId, ')
          ..write('bubbleId: $bubbleId, ')
          ..write('bedPropId: $bedPropId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    speciesId,
    name,
    stage,
    exp,
    mood,
    hunger,
    lastUpdatedAt,
    tapCount,
    tapDate,
    lastTapGainAt,
    favoriteFoodId,
    favoriteBackgroundId,
    favoriteFoodKnown,
    favoriteBackgroundKnown,
    skinId,
    personality,
    favoriteCategoryId,
    favoriteCategoryKnown,
    affectionDate,
    foodAffectionToday,
    todoAffectionToday,
    lifeTime,
    lifeTimeChangedOn,
    accessoryId,
    cardFrameId,
    trailId,
    auraId,
    bubbleId,
    bedPropId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pet &&
          other.id == this.id &&
          other.speciesId == this.speciesId &&
          other.name == this.name &&
          other.stage == this.stage &&
          other.exp == this.exp &&
          other.mood == this.mood &&
          other.hunger == this.hunger &&
          other.lastUpdatedAt == this.lastUpdatedAt &&
          other.tapCount == this.tapCount &&
          other.tapDate == this.tapDate &&
          other.lastTapGainAt == this.lastTapGainAt &&
          other.favoriteFoodId == this.favoriteFoodId &&
          other.favoriteBackgroundId == this.favoriteBackgroundId &&
          other.favoriteFoodKnown == this.favoriteFoodKnown &&
          other.favoriteBackgroundKnown == this.favoriteBackgroundKnown &&
          other.skinId == this.skinId &&
          other.personality == this.personality &&
          other.favoriteCategoryId == this.favoriteCategoryId &&
          other.favoriteCategoryKnown == this.favoriteCategoryKnown &&
          other.affectionDate == this.affectionDate &&
          other.foodAffectionToday == this.foodAffectionToday &&
          other.todoAffectionToday == this.todoAffectionToday &&
          other.lifeTime == this.lifeTime &&
          other.lifeTimeChangedOn == this.lifeTimeChangedOn &&
          other.accessoryId == this.accessoryId &&
          other.cardFrameId == this.cardFrameId &&
          other.trailId == this.trailId &&
          other.auraId == this.auraId &&
          other.bubbleId == this.bubbleId &&
          other.bedPropId == this.bedPropId);
}

class PetsCompanion extends UpdateCompanion<Pet> {
  final Value<int> id;
  final Value<String> speciesId;
  final Value<String> name;
  final Value<int> stage;
  final Value<int> exp;
  final Value<int> mood;
  final Value<int> hunger;
  final Value<DateTime> lastUpdatedAt;
  final Value<int> tapCount;
  final Value<String?> tapDate;
  final Value<DateTime?> lastTapGainAt;
  final Value<String?> favoriteFoodId;
  final Value<String?> favoriteBackgroundId;
  final Value<bool> favoriteFoodKnown;
  final Value<bool> favoriteBackgroundKnown;
  final Value<String?> skinId;
  final Value<String?> personality;
  final Value<String?> favoriteCategoryId;
  final Value<bool> favoriteCategoryKnown;
  final Value<String?> affectionDate;
  final Value<int> foodAffectionToday;
  final Value<int> todoAffectionToday;
  final Value<String?> lifeTime;
  final Value<String?> lifeTimeChangedOn;
  final Value<String?> accessoryId;
  final Value<String?> cardFrameId;
  final Value<String?> trailId;
  final Value<String?> auraId;
  final Value<String?> bubbleId;
  final Value<String?> bedPropId;
  const PetsCompanion({
    this.id = const Value.absent(),
    this.speciesId = const Value.absent(),
    this.name = const Value.absent(),
    this.stage = const Value.absent(),
    this.exp = const Value.absent(),
    this.mood = const Value.absent(),
    this.hunger = const Value.absent(),
    this.lastUpdatedAt = const Value.absent(),
    this.tapCount = const Value.absent(),
    this.tapDate = const Value.absent(),
    this.lastTapGainAt = const Value.absent(),
    this.favoriteFoodId = const Value.absent(),
    this.favoriteBackgroundId = const Value.absent(),
    this.favoriteFoodKnown = const Value.absent(),
    this.favoriteBackgroundKnown = const Value.absent(),
    this.skinId = const Value.absent(),
    this.personality = const Value.absent(),
    this.favoriteCategoryId = const Value.absent(),
    this.favoriteCategoryKnown = const Value.absent(),
    this.affectionDate = const Value.absent(),
    this.foodAffectionToday = const Value.absent(),
    this.todoAffectionToday = const Value.absent(),
    this.lifeTime = const Value.absent(),
    this.lifeTimeChangedOn = const Value.absent(),
    this.accessoryId = const Value.absent(),
    this.cardFrameId = const Value.absent(),
    this.trailId = const Value.absent(),
    this.auraId = const Value.absent(),
    this.bubbleId = const Value.absent(),
    this.bedPropId = const Value.absent(),
  });
  PetsCompanion.insert({
    this.id = const Value.absent(),
    required String speciesId,
    required String name,
    this.stage = const Value.absent(),
    this.exp = const Value.absent(),
    required int mood,
    required int hunger,
    required DateTime lastUpdatedAt,
    this.tapCount = const Value.absent(),
    this.tapDate = const Value.absent(),
    this.lastTapGainAt = const Value.absent(),
    this.favoriteFoodId = const Value.absent(),
    this.favoriteBackgroundId = const Value.absent(),
    this.favoriteFoodKnown = const Value.absent(),
    this.favoriteBackgroundKnown = const Value.absent(),
    this.skinId = const Value.absent(),
    this.personality = const Value.absent(),
    this.favoriteCategoryId = const Value.absent(),
    this.favoriteCategoryKnown = const Value.absent(),
    this.affectionDate = const Value.absent(),
    this.foodAffectionToday = const Value.absent(),
    this.todoAffectionToday = const Value.absent(),
    this.lifeTime = const Value.absent(),
    this.lifeTimeChangedOn = const Value.absent(),
    this.accessoryId = const Value.absent(),
    this.cardFrameId = const Value.absent(),
    this.trailId = const Value.absent(),
    this.auraId = const Value.absent(),
    this.bubbleId = const Value.absent(),
    this.bedPropId = const Value.absent(),
  }) : speciesId = Value(speciesId),
       name = Value(name),
       mood = Value(mood),
       hunger = Value(hunger),
       lastUpdatedAt = Value(lastUpdatedAt);
  static Insertable<Pet> custom({
    Expression<int>? id,
    Expression<String>? speciesId,
    Expression<String>? name,
    Expression<int>? stage,
    Expression<int>? exp,
    Expression<int>? mood,
    Expression<int>? hunger,
    Expression<DateTime>? lastUpdatedAt,
    Expression<int>? tapCount,
    Expression<String>? tapDate,
    Expression<DateTime>? lastTapGainAt,
    Expression<String>? favoriteFoodId,
    Expression<String>? favoriteBackgroundId,
    Expression<bool>? favoriteFoodKnown,
    Expression<bool>? favoriteBackgroundKnown,
    Expression<String>? skinId,
    Expression<String>? personality,
    Expression<String>? favoriteCategoryId,
    Expression<bool>? favoriteCategoryKnown,
    Expression<String>? affectionDate,
    Expression<int>? foodAffectionToday,
    Expression<int>? todoAffectionToday,
    Expression<String>? lifeTime,
    Expression<String>? lifeTimeChangedOn,
    Expression<String>? accessoryId,
    Expression<String>? cardFrameId,
    Expression<String>? trailId,
    Expression<String>? auraId,
    Expression<String>? bubbleId,
    Expression<String>? bedPropId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (speciesId != null) 'species_id': speciesId,
      if (name != null) 'name': name,
      if (stage != null) 'stage': stage,
      if (exp != null) 'exp': exp,
      if (mood != null) 'mood': mood,
      if (hunger != null) 'hunger': hunger,
      if (lastUpdatedAt != null) 'last_updated_at': lastUpdatedAt,
      if (tapCount != null) 'tap_count': tapCount,
      if (tapDate != null) 'tap_date': tapDate,
      if (lastTapGainAt != null) 'last_tap_gain_at': lastTapGainAt,
      if (favoriteFoodId != null) 'favorite_food_id': favoriteFoodId,
      if (favoriteBackgroundId != null)
        'favorite_background_id': favoriteBackgroundId,
      if (favoriteFoodKnown != null) 'favorite_food_known': favoriteFoodKnown,
      if (favoriteBackgroundKnown != null)
        'favorite_background_known': favoriteBackgroundKnown,
      if (skinId != null) 'skin_id': skinId,
      if (personality != null) 'personality': personality,
      if (favoriteCategoryId != null)
        'favorite_category_id': favoriteCategoryId,
      if (favoriteCategoryKnown != null)
        'favorite_category_known': favoriteCategoryKnown,
      if (affectionDate != null) 'affection_date': affectionDate,
      if (foodAffectionToday != null)
        'food_affection_today': foodAffectionToday,
      if (todoAffectionToday != null)
        'todo_affection_today': todoAffectionToday,
      if (lifeTime != null) 'life_time': lifeTime,
      if (lifeTimeChangedOn != null) 'life_time_changed_on': lifeTimeChangedOn,
      if (accessoryId != null) 'accessory_id': accessoryId,
      if (cardFrameId != null) 'card_frame_id': cardFrameId,
      if (trailId != null) 'trail_id': trailId,
      if (auraId != null) 'aura_id': auraId,
      if (bubbleId != null) 'bubble_id': bubbleId,
      if (bedPropId != null) 'bed_prop_id': bedPropId,
    });
  }

  PetsCompanion copyWith({
    Value<int>? id,
    Value<String>? speciesId,
    Value<String>? name,
    Value<int>? stage,
    Value<int>? exp,
    Value<int>? mood,
    Value<int>? hunger,
    Value<DateTime>? lastUpdatedAt,
    Value<int>? tapCount,
    Value<String?>? tapDate,
    Value<DateTime?>? lastTapGainAt,
    Value<String?>? favoriteFoodId,
    Value<String?>? favoriteBackgroundId,
    Value<bool>? favoriteFoodKnown,
    Value<bool>? favoriteBackgroundKnown,
    Value<String?>? skinId,
    Value<String?>? personality,
    Value<String?>? favoriteCategoryId,
    Value<bool>? favoriteCategoryKnown,
    Value<String?>? affectionDate,
    Value<int>? foodAffectionToday,
    Value<int>? todoAffectionToday,
    Value<String?>? lifeTime,
    Value<String?>? lifeTimeChangedOn,
    Value<String?>? accessoryId,
    Value<String?>? cardFrameId,
    Value<String?>? trailId,
    Value<String?>? auraId,
    Value<String?>? bubbleId,
    Value<String?>? bedPropId,
  }) {
    return PetsCompanion(
      id: id ?? this.id,
      speciesId: speciesId ?? this.speciesId,
      name: name ?? this.name,
      stage: stage ?? this.stage,
      exp: exp ?? this.exp,
      mood: mood ?? this.mood,
      hunger: hunger ?? this.hunger,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      tapCount: tapCount ?? this.tapCount,
      tapDate: tapDate ?? this.tapDate,
      lastTapGainAt: lastTapGainAt ?? this.lastTapGainAt,
      favoriteFoodId: favoriteFoodId ?? this.favoriteFoodId,
      favoriteBackgroundId: favoriteBackgroundId ?? this.favoriteBackgroundId,
      favoriteFoodKnown: favoriteFoodKnown ?? this.favoriteFoodKnown,
      favoriteBackgroundKnown:
          favoriteBackgroundKnown ?? this.favoriteBackgroundKnown,
      skinId: skinId ?? this.skinId,
      personality: personality ?? this.personality,
      favoriteCategoryId: favoriteCategoryId ?? this.favoriteCategoryId,
      favoriteCategoryKnown:
          favoriteCategoryKnown ?? this.favoriteCategoryKnown,
      affectionDate: affectionDate ?? this.affectionDate,
      foodAffectionToday: foodAffectionToday ?? this.foodAffectionToday,
      todoAffectionToday: todoAffectionToday ?? this.todoAffectionToday,
      lifeTime: lifeTime ?? this.lifeTime,
      lifeTimeChangedOn: lifeTimeChangedOn ?? this.lifeTimeChangedOn,
      accessoryId: accessoryId ?? this.accessoryId,
      cardFrameId: cardFrameId ?? this.cardFrameId,
      trailId: trailId ?? this.trailId,
      auraId: auraId ?? this.auraId,
      bubbleId: bubbleId ?? this.bubbleId,
      bedPropId: bedPropId ?? this.bedPropId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (speciesId.present) {
      map['species_id'] = Variable<String>(speciesId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (stage.present) {
      map['stage'] = Variable<int>(stage.value);
    }
    if (exp.present) {
      map['exp'] = Variable<int>(exp.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (hunger.present) {
      map['hunger'] = Variable<int>(hunger.value);
    }
    if (lastUpdatedAt.present) {
      map['last_updated_at'] = Variable<DateTime>(lastUpdatedAt.value);
    }
    if (tapCount.present) {
      map['tap_count'] = Variable<int>(tapCount.value);
    }
    if (tapDate.present) {
      map['tap_date'] = Variable<String>(tapDate.value);
    }
    if (lastTapGainAt.present) {
      map['last_tap_gain_at'] = Variable<DateTime>(lastTapGainAt.value);
    }
    if (favoriteFoodId.present) {
      map['favorite_food_id'] = Variable<String>(favoriteFoodId.value);
    }
    if (favoriteBackgroundId.present) {
      map['favorite_background_id'] = Variable<String>(
        favoriteBackgroundId.value,
      );
    }
    if (favoriteFoodKnown.present) {
      map['favorite_food_known'] = Variable<bool>(favoriteFoodKnown.value);
    }
    if (favoriteBackgroundKnown.present) {
      map['favorite_background_known'] = Variable<bool>(
        favoriteBackgroundKnown.value,
      );
    }
    if (skinId.present) {
      map['skin_id'] = Variable<String>(skinId.value);
    }
    if (personality.present) {
      map['personality'] = Variable<String>(personality.value);
    }
    if (favoriteCategoryId.present) {
      map['favorite_category_id'] = Variable<String>(favoriteCategoryId.value);
    }
    if (favoriteCategoryKnown.present) {
      map['favorite_category_known'] = Variable<bool>(
        favoriteCategoryKnown.value,
      );
    }
    if (affectionDate.present) {
      map['affection_date'] = Variable<String>(affectionDate.value);
    }
    if (foodAffectionToday.present) {
      map['food_affection_today'] = Variable<int>(foodAffectionToday.value);
    }
    if (todoAffectionToday.present) {
      map['todo_affection_today'] = Variable<int>(todoAffectionToday.value);
    }
    if (lifeTime.present) {
      map['life_time'] = Variable<String>(lifeTime.value);
    }
    if (lifeTimeChangedOn.present) {
      map['life_time_changed_on'] = Variable<String>(lifeTimeChangedOn.value);
    }
    if (accessoryId.present) {
      map['accessory_id'] = Variable<String>(accessoryId.value);
    }
    if (cardFrameId.present) {
      map['card_frame_id'] = Variable<String>(cardFrameId.value);
    }
    if (trailId.present) {
      map['trail_id'] = Variable<String>(trailId.value);
    }
    if (auraId.present) {
      map['aura_id'] = Variable<String>(auraId.value);
    }
    if (bubbleId.present) {
      map['bubble_id'] = Variable<String>(bubbleId.value);
    }
    if (bedPropId.present) {
      map['bed_prop_id'] = Variable<String>(bedPropId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetsCompanion(')
          ..write('id: $id, ')
          ..write('speciesId: $speciesId, ')
          ..write('name: $name, ')
          ..write('stage: $stage, ')
          ..write('exp: $exp, ')
          ..write('mood: $mood, ')
          ..write('hunger: $hunger, ')
          ..write('lastUpdatedAt: $lastUpdatedAt, ')
          ..write('tapCount: $tapCount, ')
          ..write('tapDate: $tapDate, ')
          ..write('lastTapGainAt: $lastTapGainAt, ')
          ..write('favoriteFoodId: $favoriteFoodId, ')
          ..write('favoriteBackgroundId: $favoriteBackgroundId, ')
          ..write('favoriteFoodKnown: $favoriteFoodKnown, ')
          ..write('favoriteBackgroundKnown: $favoriteBackgroundKnown, ')
          ..write('skinId: $skinId, ')
          ..write('personality: $personality, ')
          ..write('favoriteCategoryId: $favoriteCategoryId, ')
          ..write('favoriteCategoryKnown: $favoriteCategoryKnown, ')
          ..write('affectionDate: $affectionDate, ')
          ..write('foodAffectionToday: $foodAffectionToday, ')
          ..write('todoAffectionToday: $todoAffectionToday, ')
          ..write('lifeTime: $lifeTime, ')
          ..write('lifeTimeChangedOn: $lifeTimeChangedOn, ')
          ..write('accessoryId: $accessoryId, ')
          ..write('cardFrameId: $cardFrameId, ')
          ..write('trailId: $trailId, ')
          ..write('auraId: $auraId, ')
          ..write('bubbleId: $bubbleId, ')
          ..write('bedPropId: $bedPropId')
          ..write(')'))
        .toString();
  }
}

class $UserProfileTable extends UserProfile
    with TableInfo<$UserProfileTable, UserProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfileTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _activePetIdMeta = const VerificationMeta(
    'activePetId',
  );
  @override
  late final GeneratedColumn<int> activePetId = GeneratedColumn<int>(
    'active_pet_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id)',
    ),
  );
  static const VerificationMeta _lastProcessedDateMeta = const VerificationMeta(
    'lastProcessedDate',
  );
  @override
  late final GeneratedColumn<String> lastProcessedDate =
      GeneratedColumn<String>(
        'last_processed_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _onboardingDoneMeta = const VerificationMeta(
    'onboardingDone',
  );
  @override
  late final GeneratedColumn<bool> onboardingDone = GeneratedColumn<bool>(
    'onboarding_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _equippedBackgroundIdMeta =
      const VerificationMeta('equippedBackgroundId');
  @override
  late final GeneratedColumn<String> equippedBackgroundId =
      GeneratedColumn<String>(
        'equipped_background_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<TextSizeSetting, String>
  textSize = GeneratedColumn<String>(
    'text_size',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(TextSizeSetting.normal.name),
  ).withConverter<TextSizeSetting>($UserProfileTable.$convertertextSize);
  @override
  late final GeneratedColumnWithTypeConverter<ThemeSetting, String> themeMode =
      GeneratedColumn<String>(
        'theme_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ThemeSetting.system.name),
      ).withConverter<ThemeSetting>($UserProfileTable.$converterthemeMode);
  static const VerificationMeta _notifyMorningMeta = const VerificationMeta(
    'notifyMorning',
  );
  @override
  late final GeneratedColumn<bool> notifyMorning = GeneratedColumn<bool>(
    'notify_morning',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_morning" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notifyMorningMinuteMeta =
      const VerificationMeta('notifyMorningMinute');
  @override
  late final GeneratedColumn<int> notifyMorningMinute = GeneratedColumn<int>(
    'notify_morning_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8 * 60),
  );
  static const VerificationMeta _notifyEveningMeta = const VerificationMeta(
    'notifyEvening',
  );
  @override
  late final GeneratedColumn<bool> notifyEvening = GeneratedColumn<bool>(
    'notify_evening',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_evening" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notifyEveningMinuteMeta =
      const VerificationMeta('notifyEveningMinute');
  @override
  late final GeneratedColumn<int> notifyEveningMinute = GeneratedColumn<int>(
    'notify_evening_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(21 * 60),
  );
  static const VerificationMeta _notifyHabitMeta = const VerificationMeta(
    'notifyHabit',
  );
  @override
  late final GeneratedColumn<bool> notifyHabit = GeneratedColumn<bool>(
    'notify_habit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_habit" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notifyHabitMinuteMeta = const VerificationMeta(
    'notifyHabitMinute',
  );
  @override
  late final GeneratedColumn<int> notifyHabitMinute = GeneratedColumn<int>(
    'notify_habit_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20 * 60),
  );
  static const VerificationMeta _notificationAskedMeta = const VerificationMeta(
    'notificationAsked',
  );
  @override
  late final GeneratedColumn<bool> notificationAsked = GeneratedColumn<bool>(
    'notification_asked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notification_asked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstUsedDateMeta = const VerificationMeta(
    'firstUsedDate',
  );
  @override
  late final GeneratedColumn<String> firstUsedDate = GeneratedColumn<String>(
    'first_used_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cloudBackupAtMeta = const VerificationMeta(
    'cloudBackupAt',
  );
  @override
  late final GeneratedColumn<DateTime> cloudBackupAt =
      GeneratedColumn<DateTime>(
        'cloud_backup_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _loginPromptShownMeta = const VerificationMeta(
    'loginPromptShown',
  );
  @override
  late final GeneratedColumn<bool> loginPromptShown = GeneratedColumn<bool>(
    'login_prompt_shown',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("login_prompt_shown" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lockWallpaperMeta = const VerificationMeta(
    'lockWallpaper',
  );
  @override
  late final GeneratedColumn<bool> lockWallpaper = GeneratedColumn<bool>(
    'lock_wallpaper',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("lock_wallpaper" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notifyPetMeta = const VerificationMeta(
    'notifyPet',
  );
  @override
  late final GeneratedColumn<bool> notifyPet = GeneratedColumn<bool>(
    'notify_pet',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notify_pet" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _adsRemovedMeta = const VerificationMeta(
    'adsRemoved',
  );
  @override
  late final GeneratedColumn<bool> adsRemoved = GeneratedColumn<bool>(
    'ads_removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ads_removed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<String> titleId = GeneratedColumn<String>(
    'title_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activePetId,
    lastProcessedDate,
    onboardingDone,
    equippedBackgroundId,
    textSize,
    themeMode,
    notifyMorning,
    notifyMorningMinute,
    notifyEvening,
    notifyEveningMinute,
    notifyHabit,
    notifyHabitMinute,
    notificationAsked,
    firstUsedDate,
    cloudBackupAt,
    loginPromptShown,
    lockWallpaper,
    notifyPet,
    adsRemoved,
    titleId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('active_pet_id')) {
      context.handle(
        _activePetIdMeta,
        activePetId.isAcceptableOrUnknown(
          data['active_pet_id']!,
          _activePetIdMeta,
        ),
      );
    }
    if (data.containsKey('last_processed_date')) {
      context.handle(
        _lastProcessedDateMeta,
        lastProcessedDate.isAcceptableOrUnknown(
          data['last_processed_date']!,
          _lastProcessedDateMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_done')) {
      context.handle(
        _onboardingDoneMeta,
        onboardingDone.isAcceptableOrUnknown(
          data['onboarding_done']!,
          _onboardingDoneMeta,
        ),
      );
    }
    if (data.containsKey('equipped_background_id')) {
      context.handle(
        _equippedBackgroundIdMeta,
        equippedBackgroundId.isAcceptableOrUnknown(
          data['equipped_background_id']!,
          _equippedBackgroundIdMeta,
        ),
      );
    }
    if (data.containsKey('notify_morning')) {
      context.handle(
        _notifyMorningMeta,
        notifyMorning.isAcceptableOrUnknown(
          data['notify_morning']!,
          _notifyMorningMeta,
        ),
      );
    }
    if (data.containsKey('notify_morning_minute')) {
      context.handle(
        _notifyMorningMinuteMeta,
        notifyMorningMinute.isAcceptableOrUnknown(
          data['notify_morning_minute']!,
          _notifyMorningMinuteMeta,
        ),
      );
    }
    if (data.containsKey('notify_evening')) {
      context.handle(
        _notifyEveningMeta,
        notifyEvening.isAcceptableOrUnknown(
          data['notify_evening']!,
          _notifyEveningMeta,
        ),
      );
    }
    if (data.containsKey('notify_evening_minute')) {
      context.handle(
        _notifyEveningMinuteMeta,
        notifyEveningMinute.isAcceptableOrUnknown(
          data['notify_evening_minute']!,
          _notifyEveningMinuteMeta,
        ),
      );
    }
    if (data.containsKey('notify_habit')) {
      context.handle(
        _notifyHabitMeta,
        notifyHabit.isAcceptableOrUnknown(
          data['notify_habit']!,
          _notifyHabitMeta,
        ),
      );
    }
    if (data.containsKey('notify_habit_minute')) {
      context.handle(
        _notifyHabitMinuteMeta,
        notifyHabitMinute.isAcceptableOrUnknown(
          data['notify_habit_minute']!,
          _notifyHabitMinuteMeta,
        ),
      );
    }
    if (data.containsKey('notification_asked')) {
      context.handle(
        _notificationAskedMeta,
        notificationAsked.isAcceptableOrUnknown(
          data['notification_asked']!,
          _notificationAskedMeta,
        ),
      );
    }
    if (data.containsKey('first_used_date')) {
      context.handle(
        _firstUsedDateMeta,
        firstUsedDate.isAcceptableOrUnknown(
          data['first_used_date']!,
          _firstUsedDateMeta,
        ),
      );
    }
    if (data.containsKey('cloud_backup_at')) {
      context.handle(
        _cloudBackupAtMeta,
        cloudBackupAt.isAcceptableOrUnknown(
          data['cloud_backup_at']!,
          _cloudBackupAtMeta,
        ),
      );
    }
    if (data.containsKey('login_prompt_shown')) {
      context.handle(
        _loginPromptShownMeta,
        loginPromptShown.isAcceptableOrUnknown(
          data['login_prompt_shown']!,
          _loginPromptShownMeta,
        ),
      );
    }
    if (data.containsKey('lock_wallpaper')) {
      context.handle(
        _lockWallpaperMeta,
        lockWallpaper.isAcceptableOrUnknown(
          data['lock_wallpaper']!,
          _lockWallpaperMeta,
        ),
      );
    }
    if (data.containsKey('notify_pet')) {
      context.handle(
        _notifyPetMeta,
        notifyPet.isAcceptableOrUnknown(data['notify_pet']!, _notifyPetMeta),
      );
    }
    if (data.containsKey('ads_removed')) {
      context.handle(
        _adsRemovedMeta,
        adsRemoved.isAcceptableOrUnknown(data['ads_removed']!, _adsRemovedMeta),
      );
    }
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activePetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_pet_id'],
      ),
      lastProcessedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_processed_date'],
      ),
      onboardingDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_done'],
      )!,
      equippedBackgroundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipped_background_id'],
      ),
      textSize: $UserProfileTable.$convertertextSize.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}text_size'],
        )!,
      ),
      themeMode: $UserProfileTable.$converterthemeMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme_mode'],
        )!,
      ),
      notifyMorning: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_morning'],
      )!,
      notifyMorningMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notify_morning_minute'],
      )!,
      notifyEvening: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_evening'],
      )!,
      notifyEveningMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notify_evening_minute'],
      )!,
      notifyHabit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_habit'],
      )!,
      notifyHabitMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notify_habit_minute'],
      )!,
      notificationAsked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notification_asked'],
      )!,
      firstUsedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_used_date'],
      ),
      cloudBackupAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cloud_backup_at'],
      ),
      loginPromptShown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}login_prompt_shown'],
      )!,
      lockWallpaper: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}lock_wallpaper'],
      )!,
      notifyPet: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notify_pet'],
      )!,
      adsRemoved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ads_removed'],
      )!,
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_id'],
      ),
    );
  }

  @override
  $UserProfileTable createAlias(String alias) {
    return $UserProfileTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TextSizeSetting, String, String>
  $convertertextSize = const EnumNameConverter<TextSizeSetting>(
    TextSizeSetting.values,
  );
  static JsonTypeConverter2<ThemeSetting, String, String> $converterthemeMode =
      const EnumNameConverter<ThemeSetting>(ThemeSetting.values);
}

class UserProfileData extends DataClass implements Insertable<UserProfileData> {
  final int id;
  final int? activePetId;
  final String? lastProcessedDate;
  final bool onboardingDone;

  /// 장착한 배경 id (v2). 비어 있으면 기본 방.
  final String? equippedBackgroundId;

  /// 글씨 크기 (v5, PRD 3.11). 기본은 보통(휴대폰 글씨 크기 그대로).
  final TextSizeSetting textSize;

  /// 화면 테마 (v5, PRD 3.11). 기본은 휴대폰 설정 따름.
  final ThemeSetting themeMode;
  final bool notifyMorning;
  final int notifyMorningMinute;
  final bool notifyEvening;
  final int notifyEveningMinute;
  final bool notifyHabit;
  final int notifyHabitMinute;

  /// 알림 권한을 한 번 물었는지 (v6). 첫 완료 보상 안내 직후 1회만 묻는다.
  final bool notificationAsked;

  /// 처음 쓴 날 'yyyy-MM-dd' (v11, PRD 3.17). 비어 있으면 앱을 열 때 오늘로 채운다.
  /// 쓴 지 3일째 로그인 안내의 기준.
  final String? firstUsedDate;

  /// 마지막으로 클라우드에 백업한 시각 (v11). 자동 백업을 하루 한 번만 하는 기준.
  final DateTime? cloudBackupAt;

  /// 3일째 로그인 안내를 보였는지 (v11). 한 번 보이면 다시 띄우지 않는다.
  final bool loginPromptShown;

  /// 잠금화면 꾸미기 켜짐 (v14, PRD 3.19). 켜 두면 방 배경·펫이 바뀔 때 잠금화면 배경을 다시 만든다.
  final bool lockWallpaper;

  /// 펫 알림 켜짐 (v15, PRD 3.9): 배고파질 때·3일 동안 안 열었을 때.
  final bool notifyPet;

  /// 광고 제거를 샀는지 (v16, PRD 3.20). 스토어 기록으로 되살릴 수 있다.
  final bool adsRemoved;

  /// 고른 칭호(업적 id) (v18, PRD 3.24). 비어 있으면 칭호 없음.
  final String? titleId;
  const UserProfileData({
    required this.id,
    this.activePetId,
    this.lastProcessedDate,
    required this.onboardingDone,
    this.equippedBackgroundId,
    required this.textSize,
    required this.themeMode,
    required this.notifyMorning,
    required this.notifyMorningMinute,
    required this.notifyEvening,
    required this.notifyEveningMinute,
    required this.notifyHabit,
    required this.notifyHabitMinute,
    required this.notificationAsked,
    this.firstUsedDate,
    this.cloudBackupAt,
    required this.loginPromptShown,
    required this.lockWallpaper,
    required this.notifyPet,
    required this.adsRemoved,
    this.titleId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || activePetId != null) {
      map['active_pet_id'] = Variable<int>(activePetId);
    }
    if (!nullToAbsent || lastProcessedDate != null) {
      map['last_processed_date'] = Variable<String>(lastProcessedDate);
    }
    map['onboarding_done'] = Variable<bool>(onboardingDone);
    if (!nullToAbsent || equippedBackgroundId != null) {
      map['equipped_background_id'] = Variable<String>(equippedBackgroundId);
    }
    {
      map['text_size'] = Variable<String>(
        $UserProfileTable.$convertertextSize.toSql(textSize),
      );
    }
    {
      map['theme_mode'] = Variable<String>(
        $UserProfileTable.$converterthemeMode.toSql(themeMode),
      );
    }
    map['notify_morning'] = Variable<bool>(notifyMorning);
    map['notify_morning_minute'] = Variable<int>(notifyMorningMinute);
    map['notify_evening'] = Variable<bool>(notifyEvening);
    map['notify_evening_minute'] = Variable<int>(notifyEveningMinute);
    map['notify_habit'] = Variable<bool>(notifyHabit);
    map['notify_habit_minute'] = Variable<int>(notifyHabitMinute);
    map['notification_asked'] = Variable<bool>(notificationAsked);
    if (!nullToAbsent || firstUsedDate != null) {
      map['first_used_date'] = Variable<String>(firstUsedDate);
    }
    if (!nullToAbsent || cloudBackupAt != null) {
      map['cloud_backup_at'] = Variable<DateTime>(cloudBackupAt);
    }
    map['login_prompt_shown'] = Variable<bool>(loginPromptShown);
    map['lock_wallpaper'] = Variable<bool>(lockWallpaper);
    map['notify_pet'] = Variable<bool>(notifyPet);
    map['ads_removed'] = Variable<bool>(adsRemoved);
    if (!nullToAbsent || titleId != null) {
      map['title_id'] = Variable<String>(titleId);
    }
    return map;
  }

  UserProfileCompanion toCompanion(bool nullToAbsent) {
    return UserProfileCompanion(
      id: Value(id),
      activePetId: activePetId == null && nullToAbsent
          ? const Value.absent()
          : Value(activePetId),
      lastProcessedDate: lastProcessedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastProcessedDate),
      onboardingDone: Value(onboardingDone),
      equippedBackgroundId: equippedBackgroundId == null && nullToAbsent
          ? const Value.absent()
          : Value(equippedBackgroundId),
      textSize: Value(textSize),
      themeMode: Value(themeMode),
      notifyMorning: Value(notifyMorning),
      notifyMorningMinute: Value(notifyMorningMinute),
      notifyEvening: Value(notifyEvening),
      notifyEveningMinute: Value(notifyEveningMinute),
      notifyHabit: Value(notifyHabit),
      notifyHabitMinute: Value(notifyHabitMinute),
      notificationAsked: Value(notificationAsked),
      firstUsedDate: firstUsedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(firstUsedDate),
      cloudBackupAt: cloudBackupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudBackupAt),
      loginPromptShown: Value(loginPromptShown),
      lockWallpaper: Value(lockWallpaper),
      notifyPet: Value(notifyPet),
      adsRemoved: Value(adsRemoved),
      titleId: titleId == null && nullToAbsent
          ? const Value.absent()
          : Value(titleId),
    );
  }

  factory UserProfileData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileData(
      id: serializer.fromJson<int>(json['id']),
      activePetId: serializer.fromJson<int?>(json['activePetId']),
      lastProcessedDate: serializer.fromJson<String?>(
        json['lastProcessedDate'],
      ),
      onboardingDone: serializer.fromJson<bool>(json['onboardingDone']),
      equippedBackgroundId: serializer.fromJson<String?>(
        json['equippedBackgroundId'],
      ),
      textSize: $UserProfileTable.$convertertextSize.fromJson(
        serializer.fromJson<String>(json['textSize']),
      ),
      themeMode: $UserProfileTable.$converterthemeMode.fromJson(
        serializer.fromJson<String>(json['themeMode']),
      ),
      notifyMorning: serializer.fromJson<bool>(json['notifyMorning']),
      notifyMorningMinute: serializer.fromJson<int>(
        json['notifyMorningMinute'],
      ),
      notifyEvening: serializer.fromJson<bool>(json['notifyEvening']),
      notifyEveningMinute: serializer.fromJson<int>(
        json['notifyEveningMinute'],
      ),
      notifyHabit: serializer.fromJson<bool>(json['notifyHabit']),
      notifyHabitMinute: serializer.fromJson<int>(json['notifyHabitMinute']),
      notificationAsked: serializer.fromJson<bool>(json['notificationAsked']),
      firstUsedDate: serializer.fromJson<String?>(json['firstUsedDate']),
      cloudBackupAt: serializer.fromJson<DateTime?>(json['cloudBackupAt']),
      loginPromptShown: serializer.fromJson<bool>(json['loginPromptShown']),
      lockWallpaper: serializer.fromJson<bool>(json['lockWallpaper']),
      notifyPet: serializer.fromJson<bool>(json['notifyPet']),
      adsRemoved: serializer.fromJson<bool>(json['adsRemoved']),
      titleId: serializer.fromJson<String?>(json['titleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activePetId': serializer.toJson<int?>(activePetId),
      'lastProcessedDate': serializer.toJson<String?>(lastProcessedDate),
      'onboardingDone': serializer.toJson<bool>(onboardingDone),
      'equippedBackgroundId': serializer.toJson<String?>(equippedBackgroundId),
      'textSize': serializer.toJson<String>(
        $UserProfileTable.$convertertextSize.toJson(textSize),
      ),
      'themeMode': serializer.toJson<String>(
        $UserProfileTable.$converterthemeMode.toJson(themeMode),
      ),
      'notifyMorning': serializer.toJson<bool>(notifyMorning),
      'notifyMorningMinute': serializer.toJson<int>(notifyMorningMinute),
      'notifyEvening': serializer.toJson<bool>(notifyEvening),
      'notifyEveningMinute': serializer.toJson<int>(notifyEveningMinute),
      'notifyHabit': serializer.toJson<bool>(notifyHabit),
      'notifyHabitMinute': serializer.toJson<int>(notifyHabitMinute),
      'notificationAsked': serializer.toJson<bool>(notificationAsked),
      'firstUsedDate': serializer.toJson<String?>(firstUsedDate),
      'cloudBackupAt': serializer.toJson<DateTime?>(cloudBackupAt),
      'loginPromptShown': serializer.toJson<bool>(loginPromptShown),
      'lockWallpaper': serializer.toJson<bool>(lockWallpaper),
      'notifyPet': serializer.toJson<bool>(notifyPet),
      'adsRemoved': serializer.toJson<bool>(adsRemoved),
      'titleId': serializer.toJson<String?>(titleId),
    };
  }

  UserProfileData copyWith({
    int? id,
    Value<int?> activePetId = const Value.absent(),
    Value<String?> lastProcessedDate = const Value.absent(),
    bool? onboardingDone,
    Value<String?> equippedBackgroundId = const Value.absent(),
    TextSizeSetting? textSize,
    ThemeSetting? themeMode,
    bool? notifyMorning,
    int? notifyMorningMinute,
    bool? notifyEvening,
    int? notifyEveningMinute,
    bool? notifyHabit,
    int? notifyHabitMinute,
    bool? notificationAsked,
    Value<String?> firstUsedDate = const Value.absent(),
    Value<DateTime?> cloudBackupAt = const Value.absent(),
    bool? loginPromptShown,
    bool? lockWallpaper,
    bool? notifyPet,
    bool? adsRemoved,
    Value<String?> titleId = const Value.absent(),
  }) => UserProfileData(
    id: id ?? this.id,
    activePetId: activePetId.present ? activePetId.value : this.activePetId,
    lastProcessedDate: lastProcessedDate.present
        ? lastProcessedDate.value
        : this.lastProcessedDate,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    equippedBackgroundId: equippedBackgroundId.present
        ? equippedBackgroundId.value
        : this.equippedBackgroundId,
    textSize: textSize ?? this.textSize,
    themeMode: themeMode ?? this.themeMode,
    notifyMorning: notifyMorning ?? this.notifyMorning,
    notifyMorningMinute: notifyMorningMinute ?? this.notifyMorningMinute,
    notifyEvening: notifyEvening ?? this.notifyEvening,
    notifyEveningMinute: notifyEveningMinute ?? this.notifyEveningMinute,
    notifyHabit: notifyHabit ?? this.notifyHabit,
    notifyHabitMinute: notifyHabitMinute ?? this.notifyHabitMinute,
    notificationAsked: notificationAsked ?? this.notificationAsked,
    firstUsedDate: firstUsedDate.present
        ? firstUsedDate.value
        : this.firstUsedDate,
    cloudBackupAt: cloudBackupAt.present
        ? cloudBackupAt.value
        : this.cloudBackupAt,
    loginPromptShown: loginPromptShown ?? this.loginPromptShown,
    lockWallpaper: lockWallpaper ?? this.lockWallpaper,
    notifyPet: notifyPet ?? this.notifyPet,
    adsRemoved: adsRemoved ?? this.adsRemoved,
    titleId: titleId.present ? titleId.value : this.titleId,
  );
  UserProfileData copyWithCompanion(UserProfileCompanion data) {
    return UserProfileData(
      id: data.id.present ? data.id.value : this.id,
      activePetId: data.activePetId.present
          ? data.activePetId.value
          : this.activePetId,
      lastProcessedDate: data.lastProcessedDate.present
          ? data.lastProcessedDate.value
          : this.lastProcessedDate,
      onboardingDone: data.onboardingDone.present
          ? data.onboardingDone.value
          : this.onboardingDone,
      equippedBackgroundId: data.equippedBackgroundId.present
          ? data.equippedBackgroundId.value
          : this.equippedBackgroundId,
      textSize: data.textSize.present ? data.textSize.value : this.textSize,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      notifyMorning: data.notifyMorning.present
          ? data.notifyMorning.value
          : this.notifyMorning,
      notifyMorningMinute: data.notifyMorningMinute.present
          ? data.notifyMorningMinute.value
          : this.notifyMorningMinute,
      notifyEvening: data.notifyEvening.present
          ? data.notifyEvening.value
          : this.notifyEvening,
      notifyEveningMinute: data.notifyEveningMinute.present
          ? data.notifyEveningMinute.value
          : this.notifyEveningMinute,
      notifyHabit: data.notifyHabit.present
          ? data.notifyHabit.value
          : this.notifyHabit,
      notifyHabitMinute: data.notifyHabitMinute.present
          ? data.notifyHabitMinute.value
          : this.notifyHabitMinute,
      notificationAsked: data.notificationAsked.present
          ? data.notificationAsked.value
          : this.notificationAsked,
      firstUsedDate: data.firstUsedDate.present
          ? data.firstUsedDate.value
          : this.firstUsedDate,
      cloudBackupAt: data.cloudBackupAt.present
          ? data.cloudBackupAt.value
          : this.cloudBackupAt,
      loginPromptShown: data.loginPromptShown.present
          ? data.loginPromptShown.value
          : this.loginPromptShown,
      lockWallpaper: data.lockWallpaper.present
          ? data.lockWallpaper.value
          : this.lockWallpaper,
      notifyPet: data.notifyPet.present ? data.notifyPet.value : this.notifyPet,
      adsRemoved: data.adsRemoved.present
          ? data.adsRemoved.value
          : this.adsRemoved,
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileData(')
          ..write('id: $id, ')
          ..write('activePetId: $activePetId, ')
          ..write('lastProcessedDate: $lastProcessedDate, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('equippedBackgroundId: $equippedBackgroundId, ')
          ..write('textSize: $textSize, ')
          ..write('themeMode: $themeMode, ')
          ..write('notifyMorning: $notifyMorning, ')
          ..write('notifyMorningMinute: $notifyMorningMinute, ')
          ..write('notifyEvening: $notifyEvening, ')
          ..write('notifyEveningMinute: $notifyEveningMinute, ')
          ..write('notifyHabit: $notifyHabit, ')
          ..write('notifyHabitMinute: $notifyHabitMinute, ')
          ..write('notificationAsked: $notificationAsked, ')
          ..write('firstUsedDate: $firstUsedDate, ')
          ..write('cloudBackupAt: $cloudBackupAt, ')
          ..write('loginPromptShown: $loginPromptShown, ')
          ..write('lockWallpaper: $lockWallpaper, ')
          ..write('notifyPet: $notifyPet, ')
          ..write('adsRemoved: $adsRemoved, ')
          ..write('titleId: $titleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    activePetId,
    lastProcessedDate,
    onboardingDone,
    equippedBackgroundId,
    textSize,
    themeMode,
    notifyMorning,
    notifyMorningMinute,
    notifyEvening,
    notifyEveningMinute,
    notifyHabit,
    notifyHabitMinute,
    notificationAsked,
    firstUsedDate,
    cloudBackupAt,
    loginPromptShown,
    lockWallpaper,
    notifyPet,
    adsRemoved,
    titleId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileData &&
          other.id == this.id &&
          other.activePetId == this.activePetId &&
          other.lastProcessedDate == this.lastProcessedDate &&
          other.onboardingDone == this.onboardingDone &&
          other.equippedBackgroundId == this.equippedBackgroundId &&
          other.textSize == this.textSize &&
          other.themeMode == this.themeMode &&
          other.notifyMorning == this.notifyMorning &&
          other.notifyMorningMinute == this.notifyMorningMinute &&
          other.notifyEvening == this.notifyEvening &&
          other.notifyEveningMinute == this.notifyEveningMinute &&
          other.notifyHabit == this.notifyHabit &&
          other.notifyHabitMinute == this.notifyHabitMinute &&
          other.notificationAsked == this.notificationAsked &&
          other.firstUsedDate == this.firstUsedDate &&
          other.cloudBackupAt == this.cloudBackupAt &&
          other.loginPromptShown == this.loginPromptShown &&
          other.lockWallpaper == this.lockWallpaper &&
          other.notifyPet == this.notifyPet &&
          other.adsRemoved == this.adsRemoved &&
          other.titleId == this.titleId);
}

class UserProfileCompanion extends UpdateCompanion<UserProfileData> {
  final Value<int> id;
  final Value<int?> activePetId;
  final Value<String?> lastProcessedDate;
  final Value<bool> onboardingDone;
  final Value<String?> equippedBackgroundId;
  final Value<TextSizeSetting> textSize;
  final Value<ThemeSetting> themeMode;
  final Value<bool> notifyMorning;
  final Value<int> notifyMorningMinute;
  final Value<bool> notifyEvening;
  final Value<int> notifyEveningMinute;
  final Value<bool> notifyHabit;
  final Value<int> notifyHabitMinute;
  final Value<bool> notificationAsked;
  final Value<String?> firstUsedDate;
  final Value<DateTime?> cloudBackupAt;
  final Value<bool> loginPromptShown;
  final Value<bool> lockWallpaper;
  final Value<bool> notifyPet;
  final Value<bool> adsRemoved;
  final Value<String?> titleId;
  const UserProfileCompanion({
    this.id = const Value.absent(),
    this.activePetId = const Value.absent(),
    this.lastProcessedDate = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.equippedBackgroundId = const Value.absent(),
    this.textSize = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.notifyMorning = const Value.absent(),
    this.notifyMorningMinute = const Value.absent(),
    this.notifyEvening = const Value.absent(),
    this.notifyEveningMinute = const Value.absent(),
    this.notifyHabit = const Value.absent(),
    this.notifyHabitMinute = const Value.absent(),
    this.notificationAsked = const Value.absent(),
    this.firstUsedDate = const Value.absent(),
    this.cloudBackupAt = const Value.absent(),
    this.loginPromptShown = const Value.absent(),
    this.lockWallpaper = const Value.absent(),
    this.notifyPet = const Value.absent(),
    this.adsRemoved = const Value.absent(),
    this.titleId = const Value.absent(),
  });
  UserProfileCompanion.insert({
    this.id = const Value.absent(),
    this.activePetId = const Value.absent(),
    this.lastProcessedDate = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.equippedBackgroundId = const Value.absent(),
    this.textSize = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.notifyMorning = const Value.absent(),
    this.notifyMorningMinute = const Value.absent(),
    this.notifyEvening = const Value.absent(),
    this.notifyEveningMinute = const Value.absent(),
    this.notifyHabit = const Value.absent(),
    this.notifyHabitMinute = const Value.absent(),
    this.notificationAsked = const Value.absent(),
    this.firstUsedDate = const Value.absent(),
    this.cloudBackupAt = const Value.absent(),
    this.loginPromptShown = const Value.absent(),
    this.lockWallpaper = const Value.absent(),
    this.notifyPet = const Value.absent(),
    this.adsRemoved = const Value.absent(),
    this.titleId = const Value.absent(),
  });
  static Insertable<UserProfileData> custom({
    Expression<int>? id,
    Expression<int>? activePetId,
    Expression<String>? lastProcessedDate,
    Expression<bool>? onboardingDone,
    Expression<String>? equippedBackgroundId,
    Expression<String>? textSize,
    Expression<String>? themeMode,
    Expression<bool>? notifyMorning,
    Expression<int>? notifyMorningMinute,
    Expression<bool>? notifyEvening,
    Expression<int>? notifyEveningMinute,
    Expression<bool>? notifyHabit,
    Expression<int>? notifyHabitMinute,
    Expression<bool>? notificationAsked,
    Expression<String>? firstUsedDate,
    Expression<DateTime>? cloudBackupAt,
    Expression<bool>? loginPromptShown,
    Expression<bool>? lockWallpaper,
    Expression<bool>? notifyPet,
    Expression<bool>? adsRemoved,
    Expression<String>? titleId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activePetId != null) 'active_pet_id': activePetId,
      if (lastProcessedDate != null) 'last_processed_date': lastProcessedDate,
      if (onboardingDone != null) 'onboarding_done': onboardingDone,
      if (equippedBackgroundId != null)
        'equipped_background_id': equippedBackgroundId,
      if (textSize != null) 'text_size': textSize,
      if (themeMode != null) 'theme_mode': themeMode,
      if (notifyMorning != null) 'notify_morning': notifyMorning,
      if (notifyMorningMinute != null)
        'notify_morning_minute': notifyMorningMinute,
      if (notifyEvening != null) 'notify_evening': notifyEvening,
      if (notifyEveningMinute != null)
        'notify_evening_minute': notifyEveningMinute,
      if (notifyHabit != null) 'notify_habit': notifyHabit,
      if (notifyHabitMinute != null) 'notify_habit_minute': notifyHabitMinute,
      if (notificationAsked != null) 'notification_asked': notificationAsked,
      if (firstUsedDate != null) 'first_used_date': firstUsedDate,
      if (cloudBackupAt != null) 'cloud_backup_at': cloudBackupAt,
      if (loginPromptShown != null) 'login_prompt_shown': loginPromptShown,
      if (lockWallpaper != null) 'lock_wallpaper': lockWallpaper,
      if (notifyPet != null) 'notify_pet': notifyPet,
      if (adsRemoved != null) 'ads_removed': adsRemoved,
      if (titleId != null) 'title_id': titleId,
    });
  }

  UserProfileCompanion copyWith({
    Value<int>? id,
    Value<int?>? activePetId,
    Value<String?>? lastProcessedDate,
    Value<bool>? onboardingDone,
    Value<String?>? equippedBackgroundId,
    Value<TextSizeSetting>? textSize,
    Value<ThemeSetting>? themeMode,
    Value<bool>? notifyMorning,
    Value<int>? notifyMorningMinute,
    Value<bool>? notifyEvening,
    Value<int>? notifyEveningMinute,
    Value<bool>? notifyHabit,
    Value<int>? notifyHabitMinute,
    Value<bool>? notificationAsked,
    Value<String?>? firstUsedDate,
    Value<DateTime?>? cloudBackupAt,
    Value<bool>? loginPromptShown,
    Value<bool>? lockWallpaper,
    Value<bool>? notifyPet,
    Value<bool>? adsRemoved,
    Value<String?>? titleId,
  }) {
    return UserProfileCompanion(
      id: id ?? this.id,
      activePetId: activePetId ?? this.activePetId,
      lastProcessedDate: lastProcessedDate ?? this.lastProcessedDate,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      equippedBackgroundId: equippedBackgroundId ?? this.equippedBackgroundId,
      textSize: textSize ?? this.textSize,
      themeMode: themeMode ?? this.themeMode,
      notifyMorning: notifyMorning ?? this.notifyMorning,
      notifyMorningMinute: notifyMorningMinute ?? this.notifyMorningMinute,
      notifyEvening: notifyEvening ?? this.notifyEvening,
      notifyEveningMinute: notifyEveningMinute ?? this.notifyEveningMinute,
      notifyHabit: notifyHabit ?? this.notifyHabit,
      notifyHabitMinute: notifyHabitMinute ?? this.notifyHabitMinute,
      notificationAsked: notificationAsked ?? this.notificationAsked,
      firstUsedDate: firstUsedDate ?? this.firstUsedDate,
      cloudBackupAt: cloudBackupAt ?? this.cloudBackupAt,
      loginPromptShown: loginPromptShown ?? this.loginPromptShown,
      lockWallpaper: lockWallpaper ?? this.lockWallpaper,
      notifyPet: notifyPet ?? this.notifyPet,
      adsRemoved: adsRemoved ?? this.adsRemoved,
      titleId: titleId ?? this.titleId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activePetId.present) {
      map['active_pet_id'] = Variable<int>(activePetId.value);
    }
    if (lastProcessedDate.present) {
      map['last_processed_date'] = Variable<String>(lastProcessedDate.value);
    }
    if (onboardingDone.present) {
      map['onboarding_done'] = Variable<bool>(onboardingDone.value);
    }
    if (equippedBackgroundId.present) {
      map['equipped_background_id'] = Variable<String>(
        equippedBackgroundId.value,
      );
    }
    if (textSize.present) {
      map['text_size'] = Variable<String>(
        $UserProfileTable.$convertertextSize.toSql(textSize.value),
      );
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(
        $UserProfileTable.$converterthemeMode.toSql(themeMode.value),
      );
    }
    if (notifyMorning.present) {
      map['notify_morning'] = Variable<bool>(notifyMorning.value);
    }
    if (notifyMorningMinute.present) {
      map['notify_morning_minute'] = Variable<int>(notifyMorningMinute.value);
    }
    if (notifyEvening.present) {
      map['notify_evening'] = Variable<bool>(notifyEvening.value);
    }
    if (notifyEveningMinute.present) {
      map['notify_evening_minute'] = Variable<int>(notifyEveningMinute.value);
    }
    if (notifyHabit.present) {
      map['notify_habit'] = Variable<bool>(notifyHabit.value);
    }
    if (notifyHabitMinute.present) {
      map['notify_habit_minute'] = Variable<int>(notifyHabitMinute.value);
    }
    if (notificationAsked.present) {
      map['notification_asked'] = Variable<bool>(notificationAsked.value);
    }
    if (firstUsedDate.present) {
      map['first_used_date'] = Variable<String>(firstUsedDate.value);
    }
    if (cloudBackupAt.present) {
      map['cloud_backup_at'] = Variable<DateTime>(cloudBackupAt.value);
    }
    if (loginPromptShown.present) {
      map['login_prompt_shown'] = Variable<bool>(loginPromptShown.value);
    }
    if (lockWallpaper.present) {
      map['lock_wallpaper'] = Variable<bool>(lockWallpaper.value);
    }
    if (notifyPet.present) {
      map['notify_pet'] = Variable<bool>(notifyPet.value);
    }
    if (adsRemoved.present) {
      map['ads_removed'] = Variable<bool>(adsRemoved.value);
    }
    if (titleId.present) {
      map['title_id'] = Variable<String>(titleId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileCompanion(')
          ..write('id: $id, ')
          ..write('activePetId: $activePetId, ')
          ..write('lastProcessedDate: $lastProcessedDate, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('equippedBackgroundId: $equippedBackgroundId, ')
          ..write('textSize: $textSize, ')
          ..write('themeMode: $themeMode, ')
          ..write('notifyMorning: $notifyMorning, ')
          ..write('notifyMorningMinute: $notifyMorningMinute, ')
          ..write('notifyEvening: $notifyEvening, ')
          ..write('notifyEveningMinute: $notifyEveningMinute, ')
          ..write('notifyHabit: $notifyHabit, ')
          ..write('notifyHabitMinute: $notifyHabitMinute, ')
          ..write('notificationAsked: $notificationAsked, ')
          ..write('firstUsedDate: $firstUsedDate, ')
          ..write('cloudBackupAt: $cloudBackupAt, ')
          ..write('loginPromptShown: $loginPromptShown, ')
          ..write('lockWallpaper: $lockWallpaper, ')
          ..write('notifyPet: $notifyPet, ')
          ..write('adsRemoved: $adsRemoved, ')
          ..write('titleId: $titleId')
          ..write(')'))
        .toString();
  }
}

class $OwnedItemsTable extends OwnedItems
    with TableInfo<$OwnedItemsTable, OwnedItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnedItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ItemKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ItemKind>($OwnedItemsTable.$converterkind);
  static const VerificationMeta _acquiredAtMeta = const VerificationMeta(
    'acquiredAt',
  );
  @override
  late final GeneratedColumn<DateTime> acquiredAt = GeneratedColumn<DateTime>(
    'acquired_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placedXMeta = const VerificationMeta(
    'placedX',
  );
  @override
  late final GeneratedColumn<double> placedX = GeneratedColumn<double>(
    'placed_x',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placedYMeta = const VerificationMeta(
    'placedY',
  );
  @override
  late final GeneratedColumn<double> placedY = GeneratedColumn<double>(
    'placed_y',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    kind,
    acquiredAt,
    placedX,
    placedY,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owned_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnedItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('acquired_at')) {
      context.handle(
        _acquiredAtMeta,
        acquiredAt.isAcceptableOrUnknown(data['acquired_at']!, _acquiredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_acquiredAtMeta);
    }
    if (data.containsKey('placed_x')) {
      context.handle(
        _placedXMeta,
        placedX.isAcceptableOrUnknown(data['placed_x']!, _placedXMeta),
      );
    }
    if (data.containsKey('placed_y')) {
      context.handle(
        _placedYMeta,
        placedY.isAcceptableOrUnknown(data['placed_y']!, _placedYMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  OwnedItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnedItem(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      kind: $OwnedItemsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      acquiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}acquired_at'],
      )!,
      placedX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}placed_x'],
      ),
      placedY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}placed_y'],
      ),
    );
  }

  @override
  $OwnedItemsTable createAlias(String alias) {
    return $OwnedItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ItemKind, String, String> $converterkind =
      const EnumNameConverter<ItemKind>(ItemKind.values);
}

class OwnedItem extends DataClass implements Insertable<OwnedItem> {
  final String itemId;
  final ItemKind kind;
  final DateTime acquiredAt;

  /// 소품을 놓은 위치(맵 크기에 대한 비율 0~1). 놓지 않았으면 비어 있다.
  final double? placedX;
  final double? placedY;
  const OwnedItem({
    required this.itemId,
    required this.kind,
    required this.acquiredAt,
    this.placedX,
    this.placedY,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    {
      map['kind'] = Variable<String>(
        $OwnedItemsTable.$converterkind.toSql(kind),
      );
    }
    map['acquired_at'] = Variable<DateTime>(acquiredAt);
    if (!nullToAbsent || placedX != null) {
      map['placed_x'] = Variable<double>(placedX);
    }
    if (!nullToAbsent || placedY != null) {
      map['placed_y'] = Variable<double>(placedY);
    }
    return map;
  }

  OwnedItemsCompanion toCompanion(bool nullToAbsent) {
    return OwnedItemsCompanion(
      itemId: Value(itemId),
      kind: Value(kind),
      acquiredAt: Value(acquiredAt),
      placedX: placedX == null && nullToAbsent
          ? const Value.absent()
          : Value(placedX),
      placedY: placedY == null && nullToAbsent
          ? const Value.absent()
          : Value(placedY),
    );
  }

  factory OwnedItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnedItem(
      itemId: serializer.fromJson<String>(json['itemId']),
      kind: $OwnedItemsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      acquiredAt: serializer.fromJson<DateTime>(json['acquiredAt']),
      placedX: serializer.fromJson<double?>(json['placedX']),
      placedY: serializer.fromJson<double?>(json['placedY']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'kind': serializer.toJson<String>(
        $OwnedItemsTable.$converterkind.toJson(kind),
      ),
      'acquiredAt': serializer.toJson<DateTime>(acquiredAt),
      'placedX': serializer.toJson<double?>(placedX),
      'placedY': serializer.toJson<double?>(placedY),
    };
  }

  OwnedItem copyWith({
    String? itemId,
    ItemKind? kind,
    DateTime? acquiredAt,
    Value<double?> placedX = const Value.absent(),
    Value<double?> placedY = const Value.absent(),
  }) => OwnedItem(
    itemId: itemId ?? this.itemId,
    kind: kind ?? this.kind,
    acquiredAt: acquiredAt ?? this.acquiredAt,
    placedX: placedX.present ? placedX.value : this.placedX,
    placedY: placedY.present ? placedY.value : this.placedY,
  );
  OwnedItem copyWithCompanion(OwnedItemsCompanion data) {
    return OwnedItem(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      kind: data.kind.present ? data.kind.value : this.kind,
      acquiredAt: data.acquiredAt.present
          ? data.acquiredAt.value
          : this.acquiredAt,
      placedX: data.placedX.present ? data.placedX.value : this.placedX,
      placedY: data.placedY.present ? data.placedY.value : this.placedY,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnedItem(')
          ..write('itemId: $itemId, ')
          ..write('kind: $kind, ')
          ..write('acquiredAt: $acquiredAt, ')
          ..write('placedX: $placedX, ')
          ..write('placedY: $placedY')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, kind, acquiredAt, placedX, placedY);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnedItem &&
          other.itemId == this.itemId &&
          other.kind == this.kind &&
          other.acquiredAt == this.acquiredAt &&
          other.placedX == this.placedX &&
          other.placedY == this.placedY);
}

class OwnedItemsCompanion extends UpdateCompanion<OwnedItem> {
  final Value<String> itemId;
  final Value<ItemKind> kind;
  final Value<DateTime> acquiredAt;
  final Value<double?> placedX;
  final Value<double?> placedY;
  final Value<int> rowid;
  const OwnedItemsCompanion({
    this.itemId = const Value.absent(),
    this.kind = const Value.absent(),
    this.acquiredAt = const Value.absent(),
    this.placedX = const Value.absent(),
    this.placedY = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnedItemsCompanion.insert({
    required String itemId,
    required ItemKind kind,
    required DateTime acquiredAt,
    this.placedX = const Value.absent(),
    this.placedY = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       kind = Value(kind),
       acquiredAt = Value(acquiredAt);
  static Insertable<OwnedItem> custom({
    Expression<String>? itemId,
    Expression<String>? kind,
    Expression<DateTime>? acquiredAt,
    Expression<double>? placedX,
    Expression<double>? placedY,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (kind != null) 'kind': kind,
      if (acquiredAt != null) 'acquired_at': acquiredAt,
      if (placedX != null) 'placed_x': placedX,
      if (placedY != null) 'placed_y': placedY,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnedItemsCompanion copyWith({
    Value<String>? itemId,
    Value<ItemKind>? kind,
    Value<DateTime>? acquiredAt,
    Value<double?>? placedX,
    Value<double?>? placedY,
    Value<int>? rowid,
  }) {
    return OwnedItemsCompanion(
      itemId: itemId ?? this.itemId,
      kind: kind ?? this.kind,
      acquiredAt: acquiredAt ?? this.acquiredAt,
      placedX: placedX ?? this.placedX,
      placedY: placedY ?? this.placedY,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $OwnedItemsTable.$converterkind.toSql(kind.value),
      );
    }
    if (acquiredAt.present) {
      map['acquired_at'] = Variable<DateTime>(acquiredAt.value);
    }
    if (placedX.present) {
      map['placed_x'] = Variable<double>(placedX.value);
    }
    if (placedY.present) {
      map['placed_y'] = Variable<double>(placedY.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnedItemsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('kind: $kind, ')
          ..write('acquiredAt: $acquiredAt, ')
          ..write('placedX: $placedX, ')
          ..write('placedY: $placedY, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StreakFreezesTable extends StreakFreezes
    with TableInfo<$StreakFreezesTable, StreakFreeze> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreakFreezesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<DateTime> usedAt = GeneratedColumn<DateTime>(
    'used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [date, usedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streak_freezes';
  @override
  VerificationContext validateIntegrity(
    Insertable<StreakFreeze> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('used_at')) {
      context.handle(
        _usedAtMeta,
        usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_usedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  StreakFreeze map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StreakFreeze(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      usedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}used_at'],
      )!,
    );
  }

  @override
  $StreakFreezesTable createAlias(String alias) {
    return $StreakFreezesTable(attachedDatabase, alias);
  }
}

class StreakFreeze extends DataClass implements Insertable<StreakFreeze> {
  final String date;
  final DateTime usedAt;
  const StreakFreeze({required this.date, required this.usedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['used_at'] = Variable<DateTime>(usedAt);
    return map;
  }

  StreakFreezesCompanion toCompanion(bool nullToAbsent) {
    return StreakFreezesCompanion(date: Value(date), usedAt: Value(usedAt));
  }

  factory StreakFreeze.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StreakFreeze(
      date: serializer.fromJson<String>(json['date']),
      usedAt: serializer.fromJson<DateTime>(json['usedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'usedAt': serializer.toJson<DateTime>(usedAt),
    };
  }

  StreakFreeze copyWith({String? date, DateTime? usedAt}) =>
      StreakFreeze(date: date ?? this.date, usedAt: usedAt ?? this.usedAt);
  StreakFreeze copyWithCompanion(StreakFreezesCompanion data) {
    return StreakFreeze(
      date: data.date.present ? data.date.value : this.date,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StreakFreeze(')
          ..write('date: $date, ')
          ..write('usedAt: $usedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, usedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StreakFreeze &&
          other.date == this.date &&
          other.usedAt == this.usedAt);
}

class StreakFreezesCompanion extends UpdateCompanion<StreakFreeze> {
  final Value<String> date;
  final Value<DateTime> usedAt;
  final Value<int> rowid;
  const StreakFreezesCompanion({
    this.date = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StreakFreezesCompanion.insert({
    required String date,
    required DateTime usedAt,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       usedAt = Value(usedAt);
  static Insertable<StreakFreeze> custom({
    Expression<String>? date,
    Expression<DateTime>? usedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (usedAt != null) 'used_at': usedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StreakFreezesCompanion copyWith({
    Value<String>? date,
    Value<DateTime>? usedAt,
    Value<int>? rowid,
  }) {
    return StreakFreezesCompanion(
      date: date ?? this.date,
      usedAt: usedAt ?? this.usedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<DateTime>(usedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreakFreezesCompanion(')
          ..write('date: $date, ')
          ..write('usedAt: $usedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PetEventsTable extends PetEvents
    with TableInfo<$PetEventsTable, PetEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<int> petId = GeneratedColumn<int>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PetEventKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PetEventKind>($PetEventsTable.$converterkind);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    kind,
    value,
    date,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pet_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<PetEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PetEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PetEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pet_id'],
      )!,
      kind: $PetEventsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PetEventsTable createAlias(String alias) {
    return $PetEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PetEventKind, String, String> $converterkind =
      const EnumNameConverter<PetEventKind>(PetEventKind.values);
}

class PetEvent extends DataClass implements Insertable<PetEvent> {
  final int id;
  final int petId;
  final PetEventKind kind;

  /// 종류마다 다름: 단계, 먹이 등급 id, 배경 id. 입양은 비어 있음.
  final String? value;

  /// 현지 'yyyy-MM-dd'.
  final String date;
  final DateTime createdAt;
  const PetEvent({
    required this.id,
    required this.petId,
    required this.kind,
    this.value,
    required this.date,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pet_id'] = Variable<int>(petId);
    {
      map['kind'] = Variable<String>(
        $PetEventsTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    map['date'] = Variable<String>(date);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PetEventsCompanion toCompanion(bool nullToAbsent) {
    return PetEventsCompanion(
      id: Value(id),
      petId: Value(petId),
      kind: Value(kind),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      date: Value(date),
      createdAt: Value(createdAt),
    );
  }

  factory PetEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PetEvent(
      id: serializer.fromJson<int>(json['id']),
      petId: serializer.fromJson<int>(json['petId']),
      kind: $PetEventsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      value: serializer.fromJson<String?>(json['value']),
      date: serializer.fromJson<String>(json['date']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'petId': serializer.toJson<int>(petId),
      'kind': serializer.toJson<String>(
        $PetEventsTable.$converterkind.toJson(kind),
      ),
      'value': serializer.toJson<String?>(value),
      'date': serializer.toJson<String>(date),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PetEvent copyWith({
    int? id,
    int? petId,
    PetEventKind? kind,
    Value<String?> value = const Value.absent(),
    String? date,
    DateTime? createdAt,
  }) => PetEvent(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    kind: kind ?? this.kind,
    value: value.present ? value.value : this.value,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
  );
  PetEvent copyWithCompanion(PetEventsCompanion data) {
    return PetEvent(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PetEvent(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, petId, kind, value, date, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PetEvent &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.kind == this.kind &&
          other.value == this.value &&
          other.date == this.date &&
          other.createdAt == this.createdAt);
}

class PetEventsCompanion extends UpdateCompanion<PetEvent> {
  final Value<int> id;
  final Value<int> petId;
  final Value<PetEventKind> kind;
  final Value<String?> value;
  final Value<String> date;
  final Value<DateTime> createdAt;
  const PetEventsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PetEventsCompanion.insert({
    this.id = const Value.absent(),
    required int petId,
    required PetEventKind kind,
    this.value = const Value.absent(),
    required String date,
    required DateTime createdAt,
  }) : petId = Value(petId),
       kind = Value(kind),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<PetEvent> custom({
    Expression<int>? id,
    Expression<int>? petId,
    Expression<String>? kind,
    Expression<String>? value,
    Expression<String>? date,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PetEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? petId,
    Value<PetEventKind>? kind,
    Value<String?>? value,
    Value<String>? date,
    Value<DateTime>? createdAt,
  }) {
    return PetEventsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<int>(petId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $PetEventsTable.$converterkind.toSql(kind.value),
      );
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetEventsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $FoodStockTable extends FoodStock
    with TableInfo<$FoodStockTable, FoodStockData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodStockTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [foodId, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_stock';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodStockData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {foodId};
  @override
  FoodStockData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodStockData(
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $FoodStockTable createAlias(String alias) {
    return $FoodStockTable(attachedDatabase, alias);
  }
}

class FoodStockData extends DataClass implements Insertable<FoodStockData> {
  /// 먹이 등급 id (basic·snack·special, lib/features/pet/domain/foods.dart)
  final String foodId;
  final int count;
  const FoodStockData({required this.foodId, required this.count});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['food_id'] = Variable<String>(foodId);
    map['count'] = Variable<int>(count);
    return map;
  }

  FoodStockCompanion toCompanion(bool nullToAbsent) {
    return FoodStockCompanion(foodId: Value(foodId), count: Value(count));
  }

  factory FoodStockData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodStockData(
      foodId: serializer.fromJson<String>(json['foodId']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'foodId': serializer.toJson<String>(foodId),
      'count': serializer.toJson<int>(count),
    };
  }

  FoodStockData copyWith({String? foodId, int? count}) =>
      FoodStockData(foodId: foodId ?? this.foodId, count: count ?? this.count);
  FoodStockData copyWithCompanion(FoodStockCompanion data) {
    return FoodStockData(
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodStockData(')
          ..write('foodId: $foodId, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(foodId, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodStockData &&
          other.foodId == this.foodId &&
          other.count == this.count);
}

class FoodStockCompanion extends UpdateCompanion<FoodStockData> {
  final Value<String> foodId;
  final Value<int> count;
  final Value<int> rowid;
  const FoodStockCompanion({
    this.foodId = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodStockCompanion.insert({
    required String foodId,
    required int count,
    this.rowid = const Value.absent(),
  }) : foodId = Value(foodId),
       count = Value(count);
  static Insertable<FoodStockData> custom({
    Expression<String>? foodId,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (foodId != null) 'food_id': foodId,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodStockCompanion copyWith({
    Value<String>? foodId,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return FoodStockCompanion(
      foodId: foodId ?? this.foodId,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodStockCompanion(')
          ..write('foodId: $foodId, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FootprintHistoryTable extends FootprintHistory
    with TableInfo<$FootprintHistoryTable, FootprintHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FootprintHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FootprintReason, String> reason =
      GeneratedColumn<String>(
        'reason',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FootprintReason>($FootprintHistoryTable.$converterreason);
  static const VerificationMeta _refKeyMeta = const VerificationMeta('refKey');
  @override
  late final GeneratedColumn<String> refKey = GeneratedColumn<String>(
    'ref_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    reason,
    refKey,
    date,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'footprint_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<FootprintHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('ref_key')) {
      context.handle(
        _refKeyMeta,
        refKey.isAcceptableOrUnknown(data['ref_key']!, _refKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_refKeyMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FootprintHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FootprintHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      reason: $FootprintHistoryTable.$converterreason.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reason'],
        )!,
      ),
      refKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_key'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FootprintHistoryTable createAlias(String alias) {
    return $FootprintHistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FootprintReason, String, String> $converterreason =
      const EnumNameConverter<FootprintReason>(FootprintReason.values);
}

class FootprintHistoryData extends DataClass
    implements Insertable<FootprintHistoryData> {
  final int id;
  final int amount;
  final FootprintReason reason;

  /// 같은 이유로 두 번 주지 않게 하는 키(weekly:주 시작일, mission:id, ach:id,
  /// friend:펫id:Lv, exchange:아이템 id).
  final String refKey;

  /// 현지 'yyyy-MM-dd'.
  final String date;
  final DateTime createdAt;
  const FootprintHistoryData({
    required this.id,
    required this.amount,
    required this.reason,
    required this.refKey,
    required this.date,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    {
      map['reason'] = Variable<String>(
        $FootprintHistoryTable.$converterreason.toSql(reason),
      );
    }
    map['ref_key'] = Variable<String>(refKey);
    map['date'] = Variable<String>(date);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FootprintHistoryCompanion toCompanion(bool nullToAbsent) {
    return FootprintHistoryCompanion(
      id: Value(id),
      amount: Value(amount),
      reason: Value(reason),
      refKey: Value(refKey),
      date: Value(date),
      createdAt: Value(createdAt),
    );
  }

  factory FootprintHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FootprintHistoryData(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      reason: $FootprintHistoryTable.$converterreason.fromJson(
        serializer.fromJson<String>(json['reason']),
      ),
      refKey: serializer.fromJson<String>(json['refKey']),
      date: serializer.fromJson<String>(json['date']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'reason': serializer.toJson<String>(
        $FootprintHistoryTable.$converterreason.toJson(reason),
      ),
      'refKey': serializer.toJson<String>(refKey),
      'date': serializer.toJson<String>(date),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FootprintHistoryData copyWith({
    int? id,
    int? amount,
    FootprintReason? reason,
    String? refKey,
    String? date,
    DateTime? createdAt,
  }) => FootprintHistoryData(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    reason: reason ?? this.reason,
    refKey: refKey ?? this.refKey,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
  );
  FootprintHistoryData copyWithCompanion(FootprintHistoryCompanion data) {
    return FootprintHistoryData(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      refKey: data.refKey.present ? data.refKey.value : this.refKey,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FootprintHistoryData(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('refKey: $refKey, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, amount, reason, refKey, date, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FootprintHistoryData &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.refKey == this.refKey &&
          other.date == this.date &&
          other.createdAt == this.createdAt);
}

class FootprintHistoryCompanion extends UpdateCompanion<FootprintHistoryData> {
  final Value<int> id;
  final Value<int> amount;
  final Value<FootprintReason> reason;
  final Value<String> refKey;
  final Value<String> date;
  final Value<DateTime> createdAt;
  const FootprintHistoryCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.refKey = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FootprintHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required FootprintReason reason,
    required String refKey,
    required String date,
    required DateTime createdAt,
  }) : amount = Value(amount),
       reason = Value(reason),
       refKey = Value(refKey),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<FootprintHistoryData> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<String>? reason,
    Expression<String>? refKey,
    Expression<String>? date,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (refKey != null) 'ref_key': refKey,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FootprintHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<FootprintReason>? reason,
    Value<String>? refKey,
    Value<String>? date,
    Value<DateTime>? createdAt,
  }) {
    return FootprintHistoryCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      refKey: refKey ?? this.refKey,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(
        $FootprintHistoryTable.$converterreason.toSql(reason.value),
      );
    }
    if (refKey.present) {
      map['ref_key'] = Variable<String>(refKey.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FootprintHistoryCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('refKey: $refKey, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WeeklyGoalsTable extends WeeklyGoals
    with TableInfo<$WeeklyGoalsTable, WeeklyGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklyGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adjustedMeta = const VerificationMeta(
    'adjusted',
  );
  @override
  late final GeneratedColumn<bool> adjusted = GeneratedColumn<bool>(
    'adjusted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("adjusted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<DateTime> achievedAt = GeneratedColumn<DateTime>(
    'achieved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    weekStart,
    target,
    adjusted,
    achievedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeeklyGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('adjusted')) {
      context.handle(
        _adjustedMeta,
        adjusted.isAcceptableOrUnknown(data['adjusted']!, _adjustedMeta),
      );
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekStart};
  @override
  WeeklyGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklyGoal(
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      adjusted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}adjusted'],
      )!,
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}achieved_at'],
      ),
    );
  }

  @override
  $WeeklyGoalsTable createAlias(String alias) {
    return $WeeklyGoalsTable(attachedDatabase, alias);
  }
}

class WeeklyGoal extends DataClass implements Insertable<WeeklyGoal> {
  /// 그 주 월요일 'yyyy-MM-dd'.
  final String weekStart;
  final int target;

  /// 그 주에 직접 바꿨는지(한 번만 바꿀 수 있다).
  final bool adjusted;
  final DateTime? achievedAt;
  const WeeklyGoal({
    required this.weekStart,
    required this.target,
    required this.adjusted,
    this.achievedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['week_start'] = Variable<String>(weekStart);
    map['target'] = Variable<int>(target);
    map['adjusted'] = Variable<bool>(adjusted);
    if (!nullToAbsent || achievedAt != null) {
      map['achieved_at'] = Variable<DateTime>(achievedAt);
    }
    return map;
  }

  WeeklyGoalsCompanion toCompanion(bool nullToAbsent) {
    return WeeklyGoalsCompanion(
      weekStart: Value(weekStart),
      target: Value(target),
      adjusted: Value(adjusted),
      achievedAt: achievedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(achievedAt),
    );
  }

  factory WeeklyGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklyGoal(
      weekStart: serializer.fromJson<String>(json['weekStart']),
      target: serializer.fromJson<int>(json['target']),
      adjusted: serializer.fromJson<bool>(json['adjusted']),
      achievedAt: serializer.fromJson<DateTime?>(json['achievedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekStart': serializer.toJson<String>(weekStart),
      'target': serializer.toJson<int>(target),
      'adjusted': serializer.toJson<bool>(adjusted),
      'achievedAt': serializer.toJson<DateTime?>(achievedAt),
    };
  }

  WeeklyGoal copyWith({
    String? weekStart,
    int? target,
    bool? adjusted,
    Value<DateTime?> achievedAt = const Value.absent(),
  }) => WeeklyGoal(
    weekStart: weekStart ?? this.weekStart,
    target: target ?? this.target,
    adjusted: adjusted ?? this.adjusted,
    achievedAt: achievedAt.present ? achievedAt.value : this.achievedAt,
  );
  WeeklyGoal copyWithCompanion(WeeklyGoalsCompanion data) {
    return WeeklyGoal(
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      target: data.target.present ? data.target.value : this.target,
      adjusted: data.adjusted.present ? data.adjusted.value : this.adjusted,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyGoal(')
          ..write('weekStart: $weekStart, ')
          ..write('target: $target, ')
          ..write('adjusted: $adjusted, ')
          ..write('achievedAt: $achievedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(weekStart, target, adjusted, achievedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklyGoal &&
          other.weekStart == this.weekStart &&
          other.target == this.target &&
          other.adjusted == this.adjusted &&
          other.achievedAt == this.achievedAt);
}

class WeeklyGoalsCompanion extends UpdateCompanion<WeeklyGoal> {
  final Value<String> weekStart;
  final Value<int> target;
  final Value<bool> adjusted;
  final Value<DateTime?> achievedAt;
  final Value<int> rowid;
  const WeeklyGoalsCompanion({
    this.weekStart = const Value.absent(),
    this.target = const Value.absent(),
    this.adjusted = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeklyGoalsCompanion.insert({
    required String weekStart,
    required int target,
    this.adjusted = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : weekStart = Value(weekStart),
       target = Value(target);
  static Insertable<WeeklyGoal> custom({
    Expression<String>? weekStart,
    Expression<int>? target,
    Expression<bool>? adjusted,
    Expression<DateTime>? achievedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (weekStart != null) 'week_start': weekStart,
      if (target != null) 'target': target,
      if (adjusted != null) 'adjusted': adjusted,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeklyGoalsCompanion copyWith({
    Value<String>? weekStart,
    Value<int>? target,
    Value<bool>? adjusted,
    Value<DateTime?>? achievedAt,
    Value<int>? rowid,
  }) {
    return WeeklyGoalsCompanion(
      weekStart: weekStart ?? this.weekStart,
      target: target ?? this.target,
      adjusted: adjusted ?? this.adjusted,
      achievedAt: achievedAt ?? this.achievedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (adjusted.present) {
      map['adjusted'] = Variable<bool>(adjusted.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<DateTime>(achievedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyGoalsCompanion(')
          ..write('weekStart: $weekStart, ')
          ..write('target: $target, ')
          ..write('adjusted: $adjusted, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchievementsTable extends Achievements
    with TableInfo<$AchievementsTable, Achievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<DateTime> achievedAt = GeneratedColumn<DateTime>(
    'achieved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, achievedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Achievement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_achievedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Achievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Achievement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}achieved_at'],
      )!,
    );
  }

  @override
  $AchievementsTable createAlias(String alias) {
    return $AchievementsTable(attachedDatabase, alias);
  }
}

class Achievement extends DataClass implements Insertable<Achievement> {
  /// `ach:업적 id` 또는 `mission:미션 id`.
  final String id;
  final DateTime achievedAt;
  const Achievement({required this.id, required this.achievedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['achieved_at'] = Variable<DateTime>(achievedAt);
    return map;
  }

  AchievementsCompanion toCompanion(bool nullToAbsent) {
    return AchievementsCompanion(id: Value(id), achievedAt: Value(achievedAt));
  }

  factory Achievement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Achievement(
      id: serializer.fromJson<String>(json['id']),
      achievedAt: serializer.fromJson<DateTime>(json['achievedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'achievedAt': serializer.toJson<DateTime>(achievedAt),
    };
  }

  Achievement copyWith({String? id, DateTime? achievedAt}) =>
      Achievement(id: id ?? this.id, achievedAt: achievedAt ?? this.achievedAt);
  Achievement copyWithCompanion(AchievementsCompanion data) {
    return Achievement(
      id: data.id.present ? data.id.value : this.id,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Achievement(')
          ..write('id: $id, ')
          ..write('achievedAt: $achievedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, achievedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Achievement &&
          other.id == this.id &&
          other.achievedAt == this.achievedAt);
}

class AchievementsCompanion extends UpdateCompanion<Achievement> {
  final Value<String> id;
  final Value<DateTime> achievedAt;
  final Value<int> rowid;
  const AchievementsCompanion({
    this.id = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementsCompanion.insert({
    required String id,
    required DateTime achievedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       achievedAt = Value(achievedAt);
  static Insertable<Achievement> custom({
    Expression<String>? id,
    Expression<DateTime>? achievedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? achievedAt,
    Value<int>? rowid,
  }) {
    return AchievementsCompanion(
      id: id ?? this.id,
      achievedAt: achievedAt ?? this.achievedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<DateTime>(achievedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsCompanion(')
          ..write('id: $id, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DexSeenTable extends DexSeen with TableInfo<$DexSeenTable, DexSeenData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DexSeenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<String> speciesId = GeneratedColumn<String>(
    'species_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenAtMeta = const VerificationMeta('seenAt');
  @override
  late final GeneratedColumn<DateTime> seenAt = GeneratedColumn<DateTime>(
    'seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [speciesId, kind, value, seenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dex_seen';
  @override
  VerificationContext validateIntegrity(
    Insertable<DexSeenData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('seen_at')) {
      context.handle(
        _seenAtMeta,
        seenAt.isAcceptableOrUnknown(data['seen_at']!, _seenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_seenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {speciesId, kind, value};
  @override
  DexSeenData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DexSeenData(
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      seenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}seen_at'],
      )!,
    );
  }

  @override
  $DexSeenTable createAlias(String alias) {
    return $DexSeenTable(attachedDatabase, alias);
  }
}

class DexSeenData extends DataClass implements Insertable<DexSeenData> {
  final String speciesId;

  /// 종류. 'move'(모션).
  final String kind;

  /// 종류마다 다름. 모션은 PetMove 이름.
  final String value;
  final DateTime seenAt;
  const DexSeenData({
    required this.speciesId,
    required this.kind,
    required this.value,
    required this.seenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['species_id'] = Variable<String>(speciesId);
    map['kind'] = Variable<String>(kind);
    map['value'] = Variable<String>(value);
    map['seen_at'] = Variable<DateTime>(seenAt);
    return map;
  }

  DexSeenCompanion toCompanion(bool nullToAbsent) {
    return DexSeenCompanion(
      speciesId: Value(speciesId),
      kind: Value(kind),
      value: Value(value),
      seenAt: Value(seenAt),
    );
  }

  factory DexSeenData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DexSeenData(
      speciesId: serializer.fromJson<String>(json['speciesId']),
      kind: serializer.fromJson<String>(json['kind']),
      value: serializer.fromJson<String>(json['value']),
      seenAt: serializer.fromJson<DateTime>(json['seenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'speciesId': serializer.toJson<String>(speciesId),
      'kind': serializer.toJson<String>(kind),
      'value': serializer.toJson<String>(value),
      'seenAt': serializer.toJson<DateTime>(seenAt),
    };
  }

  DexSeenData copyWith({
    String? speciesId,
    String? kind,
    String? value,
    DateTime? seenAt,
  }) => DexSeenData(
    speciesId: speciesId ?? this.speciesId,
    kind: kind ?? this.kind,
    value: value ?? this.value,
    seenAt: seenAt ?? this.seenAt,
  );
  DexSeenData copyWithCompanion(DexSeenCompanion data) {
    return DexSeenData(
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
      seenAt: data.seenAt.present ? data.seenAt.value : this.seenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DexSeenData(')
          ..write('speciesId: $speciesId, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('seenAt: $seenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(speciesId, kind, value, seenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DexSeenData &&
          other.speciesId == this.speciesId &&
          other.kind == this.kind &&
          other.value == this.value &&
          other.seenAt == this.seenAt);
}

class DexSeenCompanion extends UpdateCompanion<DexSeenData> {
  final Value<String> speciesId;
  final Value<String> kind;
  final Value<String> value;
  final Value<DateTime> seenAt;
  final Value<int> rowid;
  const DexSeenCompanion({
    this.speciesId = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.seenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DexSeenCompanion.insert({
    required String speciesId,
    required String kind,
    required String value,
    required DateTime seenAt,
    this.rowid = const Value.absent(),
  }) : speciesId = Value(speciesId),
       kind = Value(kind),
       value = Value(value),
       seenAt = Value(seenAt);
  static Insertable<DexSeenData> custom({
    Expression<String>? speciesId,
    Expression<String>? kind,
    Expression<String>? value,
    Expression<DateTime>? seenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (speciesId != null) 'species_id': speciesId,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (seenAt != null) 'seen_at': seenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DexSeenCompanion copyWith({
    Value<String>? speciesId,
    Value<String>? kind,
    Value<String>? value,
    Value<DateTime>? seenAt,
    Value<int>? rowid,
  }) {
    return DexSeenCompanion(
      speciesId: speciesId ?? this.speciesId,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      seenAt: seenAt ?? this.seenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (speciesId.present) {
      map['species_id'] = Variable<String>(speciesId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (seenAt.present) {
      map['seen_at'] = Variable<DateTime>(seenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DexSeenCompanion(')
          ..write('speciesId: $speciesId, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('seenAt: $seenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TodosTable todos = $TodosTable(this);
  late final $ChecklistItemsTable checklistItems = $ChecklistItemsTable(this);
  late final $TodoOccurrencesTable todoOccurrences = $TodoOccurrencesTable(
    this,
  );
  late final $PointHistoryTable pointHistory = $PointHistoryTable(this);
  late final $PetsTable pets = $PetsTable(this);
  late final $UserProfileTable userProfile = $UserProfileTable(this);
  late final $OwnedItemsTable ownedItems = $OwnedItemsTable(this);
  late final $StreakFreezesTable streakFreezes = $StreakFreezesTable(this);
  late final $PetEventsTable petEvents = $PetEventsTable(this);
  late final $FoodStockTable foodStock = $FoodStockTable(this);
  late final $FootprintHistoryTable footprintHistory = $FootprintHistoryTable(
    this,
  );
  late final $WeeklyGoalsTable weeklyGoals = $WeeklyGoalsTable(this);
  late final $AchievementsTable achievements = $AchievementsTable(this);
  late final $DexSeenTable dexSeen = $DexSeenTable(this);
  late final Index todosDate = Index(
    'todos_date',
    'CREATE INDEX todos_date ON todos (date)',
  );
  late final Index todoOccurrencesDate = Index(
    'todo_occurrences_date',
    'CREATE INDEX todo_occurrences_date ON todo_occurrences (date)',
  );
  late final Index pointHistoryDate = Index(
    'point_history_date',
    'CREATE INDEX point_history_date ON point_history (date)',
  );
  late final Index petEventsPet = Index(
    'pet_events_pet',
    'CREATE INDEX pet_events_pet ON pet_events (pet_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    todos,
    checklistItems,
    todoOccurrences,
    pointHistory,
    pets,
    userProfile,
    ownedItems,
    streakFreezes,
    petEvents,
    foodStock,
    footprintHistory,
    weeklyGoals,
    achievements,
    dexSeen,
    todosDate,
    todoOccurrencesDate,
    pointHistoryDate,
    petEventsPet,
  ];
}

typedef $$TodosTableCreateCompanionBuilder =
    TodosCompanion Function({
      Value<int> id,
      required TodoType type,
      required String title,
      required Difficulty difficulty,
      Value<String?> categoryId,
      Value<String?> date,
      Value<String?> originalDate,
      Value<int?> repeatWeekdays,
      Value<int?> timeMinute,
      required String startDate,
      required DateTime createdAt,
      Value<DateTime?> deletedAt,
    });
typedef $$TodosTableUpdateCompanionBuilder =
    TodosCompanion Function({
      Value<int> id,
      Value<TodoType> type,
      Value<String> title,
      Value<Difficulty> difficulty,
      Value<String?> categoryId,
      Value<String?> date,
      Value<String?> originalDate,
      Value<int?> repeatWeekdays,
      Value<int?> timeMinute,
      Value<String> startDate,
      Value<DateTime> createdAt,
      Value<DateTime?> deletedAt,
    });

final class $$TodosTableReferences
    extends BaseReferences<_$AppDatabase, $TodosTable, Todo> {
  $$TodosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChecklistItemsTable, List<ChecklistItem>>
  _checklistItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.checklistItems,
    aliasName: 'todos__id__checklist_items__todo_id',
  );

  $$ChecklistItemsTableProcessedTableManager get checklistItemsRefs {
    final manager = $$ChecklistItemsTableTableManager(
      $_db,
      $_db.checklistItems,
    ).filter((f) => f.todoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_checklistItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TodoOccurrencesTable, List<TodoOccurrence>>
  _todoOccurrencesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.todoOccurrences,
    aliasName: 'todos__id__todo_occurrences__todo_id',
  );

  $$TodoOccurrencesTableProcessedTableManager get todoOccurrencesRefs {
    final manager = $$TodoOccurrencesTableTableManager(
      $_db,
      $_db.todoOccurrences,
    ).filter((f) => f.todoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _todoOccurrencesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TodosTableFilterComposer extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TodoType, TodoType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Difficulty, Difficulty, String>
  get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatWeekdays => $composableBuilder(
    column: $table.repeatWeekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeMinute => $composableBuilder(
    column: $table.timeMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> checklistItemsRefs(
    Expression<bool> Function($$ChecklistItemsTableFilterComposer f) f,
  ) {
    final $$ChecklistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistItems,
      getReferencedColumn: (t) => t.todoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistItemsTableFilterComposer(
            $db: $db,
            $table: $db.checklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> todoOccurrencesRefs(
    Expression<bool> Function($$TodoOccurrencesTableFilterComposer f) f,
  ) {
    final $$TodoOccurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.todoOccurrences,
      getReferencedColumn: (t) => t.todoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodoOccurrencesTableFilterComposer(
            $db: $db,
            $table: $db.todoOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TodosTableOrderingComposer
    extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatWeekdays => $composableBuilder(
    column: $table.repeatWeekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeMinute => $composableBuilder(
    column: $table.timeMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TodosTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodosTable> {
  $$TodosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TodoType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Difficulty, String> get difficulty =>
      $composableBuilder(
        column: $table.difficulty,
        builder: (column) => column,
      );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatWeekdays => $composableBuilder(
    column: $table.repeatWeekdays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timeMinute => $composableBuilder(
    column: $table.timeMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> checklistItemsRefs<T extends Object>(
    Expression<T> Function($$ChecklistItemsTableAnnotationComposer a) f,
  ) {
    final $$ChecklistItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistItems,
      getReferencedColumn: (t) => t.todoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.checklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> todoOccurrencesRefs<T extends Object>(
    Expression<T> Function($$TodoOccurrencesTableAnnotationComposer a) f,
  ) {
    final $$TodoOccurrencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.todoOccurrences,
      getReferencedColumn: (t) => t.todoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodoOccurrencesTableAnnotationComposer(
            $db: $db,
            $table: $db.todoOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TodosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TodosTable,
          Todo,
          $$TodosTableFilterComposer,
          $$TodosTableOrderingComposer,
          $$TodosTableAnnotationComposer,
          $$TodosTableCreateCompanionBuilder,
          $$TodosTableUpdateCompanionBuilder,
          (Todo, $$TodosTableReferences),
          Todo,
          PrefetchHooks Function({
            bool checklistItemsRefs,
            bool todoOccurrencesRefs,
          })
        > {
  $$TodosTableTableManager(_$AppDatabase db, $TodosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<TodoType> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<Difficulty> difficulty = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> date = const Value.absent(),
                Value<String?> originalDate = const Value.absent(),
                Value<int?> repeatWeekdays = const Value.absent(),
                Value<int?> timeMinute = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
              }) => TodosCompanion(
                id: id,
                type: type,
                title: title,
                difficulty: difficulty,
                categoryId: categoryId,
                date: date,
                originalDate: originalDate,
                repeatWeekdays: repeatWeekdays,
                timeMinute: timeMinute,
                startDate: startDate,
                createdAt: createdAt,
                deletedAt: deletedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required TodoType type,
                required String title,
                required Difficulty difficulty,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> date = const Value.absent(),
                Value<String?> originalDate = const Value.absent(),
                Value<int?> repeatWeekdays = const Value.absent(),
                Value<int?> timeMinute = const Value.absent(),
                required String startDate,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
              }) => TodosCompanion.insert(
                id: id,
                type: type,
                title: title,
                difficulty: difficulty,
                categoryId: categoryId,
                date: date,
                originalDate: originalDate,
                repeatWeekdays: repeatWeekdays,
                timeMinute: timeMinute,
                startDate: startDate,
                createdAt: createdAt,
                deletedAt: deletedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TodosTable, Todo>(table),
                  $$TodosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({checklistItemsRefs = false, todoOccurrencesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (checklistItemsRefs) db.checklistItems,
                    if (todoOccurrencesRefs) db.todoOccurrences,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (checklistItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Todo,
                          $TodosTable,
                          ChecklistItem,
                          $ChecklistItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TodosTableReferences
                              ._checklistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TodosTableReferences(
                                db,
                                table,
                                p0,
                              ).checklistItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'todo_id',
                          typedResults: items,
                        ),
                      if (todoOccurrencesRefs)
                        await $_getPrefetchedDataByColumns<
                          Todo,
                          $TodosTable,
                          TodoOccurrence,
                          $TodoOccurrencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TodosTableReferences
                              ._todoOccurrencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TodosTableReferences(
                                db,
                                table,
                                p0,
                              ).todoOccurrencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'todo_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TodosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TodosTable,
      Todo,
      $$TodosTableFilterComposer,
      $$TodosTableOrderingComposer,
      $$TodosTableAnnotationComposer,
      $$TodosTableCreateCompanionBuilder,
      $$TodosTableUpdateCompanionBuilder,
      (Todo, $$TodosTableReferences),
      Todo,
      PrefetchHooks Function({
        bool checklistItemsRefs,
        bool todoOccurrencesRefs,
      })
    >;
typedef $$ChecklistItemsTableCreateCompanionBuilder =
    ChecklistItemsCompanion Function({
      Value<int> id,
      required int todoId,
      required String title,
      Value<bool> checked,
      required int sortOrder,
    });
typedef $$ChecklistItemsTableUpdateCompanionBuilder =
    ChecklistItemsCompanion Function({
      Value<int> id,
      Value<int> todoId,
      Value<String> title,
      Value<bool> checked,
      Value<int> sortOrder,
    });

final class $$ChecklistItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ChecklistItemsTable, ChecklistItem> {
  $$ChecklistItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TodosTable _todoIdTable(_$AppDatabase db) =>
      db.todos.createAlias('checklist_items__todo_id__todos__id');

  $$TodosTableProcessedTableManager get todoId {
    final $_column = $_itemColumn<int>('todo_id')!;

    final manager = $$TodosTableTableManager(
      $_db,
      $_db.todos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_todoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChecklistItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$TodosTableFilterComposer get todoId {
    final $$TodosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.todoId,
      referencedTable: $db.todos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodosTableFilterComposer(
            $db: $db,
            $table: $db.todos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$TodosTableOrderingComposer get todoId {
    final $$TodosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.todoId,
      referencedTable: $db.todos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodosTableOrderingComposer(
            $db: $db,
            $table: $db.todos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get checked =>
      $composableBuilder(column: $table.checked, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$TodosTableAnnotationComposer get todoId {
    final $$TodosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.todoId,
      referencedTable: $db.todos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodosTableAnnotationComposer(
            $db: $db,
            $table: $db.todos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChecklistItemsTable,
          ChecklistItem,
          $$ChecklistItemsTableFilterComposer,
          $$ChecklistItemsTableOrderingComposer,
          $$ChecklistItemsTableAnnotationComposer,
          $$ChecklistItemsTableCreateCompanionBuilder,
          $$ChecklistItemsTableUpdateCompanionBuilder,
          (ChecklistItem, $$ChecklistItemsTableReferences),
          ChecklistItem,
          PrefetchHooks Function({bool todoId})
        > {
  $$ChecklistItemsTableTableManager(
    _$AppDatabase db,
    $ChecklistItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChecklistItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChecklistItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChecklistItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> todoId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ChecklistItemsCompanion(
                id: id,
                todoId: todoId,
                title: title,
                checked: checked,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int todoId,
                required String title,
                Value<bool> checked = const Value.absent(),
                required int sortOrder,
              }) => ChecklistItemsCompanion.insert(
                id: id,
                todoId: todoId,
                title: title,
                checked: checked,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChecklistItemsTable, ChecklistItem>(table),
                  $$ChecklistItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({todoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (todoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.todoId,
                                referencedTable: $$ChecklistItemsTableReferences
                                    ._todoIdTable(db),
                                referencedColumn:
                                    $$ChecklistItemsTableReferences
                                        ._todoIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChecklistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChecklistItemsTable,
      ChecklistItem,
      $$ChecklistItemsTableFilterComposer,
      $$ChecklistItemsTableOrderingComposer,
      $$ChecklistItemsTableAnnotationComposer,
      $$ChecklistItemsTableCreateCompanionBuilder,
      $$ChecklistItemsTableUpdateCompanionBuilder,
      (ChecklistItem, $$ChecklistItemsTableReferences),
      ChecklistItem,
      PrefetchHooks Function({bool todoId})
    >;
typedef $$TodoOccurrencesTableCreateCompanionBuilder =
    TodoOccurrencesCompanion Function({
      Value<int> id,
      required int todoId,
      required String date,
      required OccurrenceStatus status,
      Value<DateTime?> completedAt,
    });
typedef $$TodoOccurrencesTableUpdateCompanionBuilder =
    TodoOccurrencesCompanion Function({
      Value<int> id,
      Value<int> todoId,
      Value<String> date,
      Value<OccurrenceStatus> status,
      Value<DateTime?> completedAt,
    });

final class $$TodoOccurrencesTableReferences
    extends
        BaseReferences<_$AppDatabase, $TodoOccurrencesTable, TodoOccurrence> {
  $$TodoOccurrencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TodosTable _todoIdTable(_$AppDatabase db) =>
      db.todos.createAlias('todo_occurrences__todo_id__todos__id');

  $$TodosTableProcessedTableManager get todoId {
    final $_column = $_itemColumn<int>('todo_id')!;

    final manager = $$TodosTableTableManager(
      $_db,
      $_db.todos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_todoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PointHistoryTable, List<PointHistoryData>>
  _pointHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pointHistory,
    aliasName: 'todo_occurrences__id__point_history__occurrence_id',
  );

  $$PointHistoryTableProcessedTableManager get pointHistoryRefs {
    final manager = $$PointHistoryTableTableManager(
      $_db,
      $_db.pointHistory,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pointHistoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TodoOccurrencesTableFilterComposer
    extends Composer<_$AppDatabase, $TodoOccurrencesTable> {
  $$TodoOccurrencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OccurrenceStatus, OccurrenceStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TodosTableFilterComposer get todoId {
    final $$TodosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.todoId,
      referencedTable: $db.todos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodosTableFilterComposer(
            $db: $db,
            $table: $db.todos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> pointHistoryRefs(
    Expression<bool> Function($$PointHistoryTableFilterComposer f) f,
  ) {
    final $$PointHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointHistory,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointHistoryTableFilterComposer(
            $db: $db,
            $table: $db.pointHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TodoOccurrencesTableOrderingComposer
    extends Composer<_$AppDatabase, $TodoOccurrencesTable> {
  $$TodoOccurrencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TodosTableOrderingComposer get todoId {
    final $$TodosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.todoId,
      referencedTable: $db.todos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodosTableOrderingComposer(
            $db: $db,
            $table: $db.todos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TodoOccurrencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodoOccurrencesTable> {
  $$TodoOccurrencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OccurrenceStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$TodosTableAnnotationComposer get todoId {
    final $$TodosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.todoId,
      referencedTable: $db.todos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodosTableAnnotationComposer(
            $db: $db,
            $table: $db.todos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> pointHistoryRefs<T extends Object>(
    Expression<T> Function($$PointHistoryTableAnnotationComposer a) f,
  ) {
    final $$PointHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointHistory,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.pointHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TodoOccurrencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TodoOccurrencesTable,
          TodoOccurrence,
          $$TodoOccurrencesTableFilterComposer,
          $$TodoOccurrencesTableOrderingComposer,
          $$TodoOccurrencesTableAnnotationComposer,
          $$TodoOccurrencesTableCreateCompanionBuilder,
          $$TodoOccurrencesTableUpdateCompanionBuilder,
          (TodoOccurrence, $$TodoOccurrencesTableReferences),
          TodoOccurrence,
          PrefetchHooks Function({bool todoId, bool pointHistoryRefs})
        > {
  $$TodoOccurrencesTableTableManager(
    _$AppDatabase db,
    $TodoOccurrencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodoOccurrencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodoOccurrencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodoOccurrencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> todoId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<OccurrenceStatus> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
              }) => TodoOccurrencesCompanion(
                id: id,
                todoId: todoId,
                date: date,
                status: status,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int todoId,
                required String date,
                required OccurrenceStatus status,
                Value<DateTime?> completedAt = const Value.absent(),
              }) => TodoOccurrencesCompanion.insert(
                id: id,
                todoId: todoId,
                date: date,
                status: status,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TodoOccurrencesTable, TodoOccurrence>(table),
                  $$TodoOccurrencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({todoId = false, pointHistoryRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (pointHistoryRefs) db.pointHistory],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (todoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.todoId,
                                referencedTable:
                                    $$TodoOccurrencesTableReferences
                                        ._todoIdTable(db),
                                referencedColumn:
                                    $$TodoOccurrencesTableReferences
                                        ._todoIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pointHistoryRefs)
                    await $_getPrefetchedDataByColumns<
                      TodoOccurrence,
                      $TodoOccurrencesTable,
                      PointHistoryData,
                      $PointHistoryTable
                    >(
                      currentTable: table,
                      referencedTable: $$TodoOccurrencesTableReferences
                          ._pointHistoryRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TodoOccurrencesTableReferences(
                            db,
                            table,
                            p0,
                          ).pointHistoryRefs,
                      currentColumn: 'id',
                      referencedColumn: 'occurrence_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TodoOccurrencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TodoOccurrencesTable,
      TodoOccurrence,
      $$TodoOccurrencesTableFilterComposer,
      $$TodoOccurrencesTableOrderingComposer,
      $$TodoOccurrencesTableAnnotationComposer,
      $$TodoOccurrencesTableCreateCompanionBuilder,
      $$TodoOccurrencesTableUpdateCompanionBuilder,
      (TodoOccurrence, $$TodoOccurrencesTableReferences),
      TodoOccurrence,
      PrefetchHooks Function({bool todoId, bool pointHistoryRefs})
    >;
typedef $$PointHistoryTableCreateCompanionBuilder =
    PointHistoryCompanion Function({
      Value<int> id,
      required int amount,
      required PointReason reason,
      required String date,
      Value<int?> occurrenceId,
      Value<String?> itemId,
      required DateTime createdAt,
      Value<String?> purchaseId,
    });
typedef $$PointHistoryTableUpdateCompanionBuilder =
    PointHistoryCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<PointReason> reason,
      Value<String> date,
      Value<int?> occurrenceId,
      Value<String?> itemId,
      Value<DateTime> createdAt,
      Value<String?> purchaseId,
    });

final class $$PointHistoryTableReferences
    extends
        BaseReferences<_$AppDatabase, $PointHistoryTable, PointHistoryData> {
  $$PointHistoryTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TodoOccurrencesTable _occurrenceIdTable(_$AppDatabase db) => db
      .todoOccurrences
      .createAlias('point_history__occurrence_id__todo_occurrences__id');

  $$TodoOccurrencesTableProcessedTableManager? get occurrenceId {
    final $_column = $_itemColumn<int>('occurrence_id');
    if ($_column == null) return null;
    final manager = $$TodoOccurrencesTableTableManager(
      $_db,
      $_db.todoOccurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PointHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $PointHistoryTable> {
  $$PointHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PointReason, PointReason, String> get reason =>
      $composableBuilder(
        column: $table.reason,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnFilters(column),
  );

  $$TodoOccurrencesTableFilterComposer get occurrenceId {
    final $$TodoOccurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.todoOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodoOccurrencesTableFilterComposer(
            $db: $db,
            $table: $db.todoOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PointHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $PointHistoryTable> {
  $$PointHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnOrderings(column),
  );

  $$TodoOccurrencesTableOrderingComposer get occurrenceId {
    final $$TodoOccurrencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.todoOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodoOccurrencesTableOrderingComposer(
            $db: $db,
            $table: $db.todoOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PointHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $PointHistoryTable> {
  $$PointHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PointReason, String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => column,
  );

  $$TodoOccurrencesTableAnnotationComposer get occurrenceId {
    final $$TodoOccurrencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.todoOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TodoOccurrencesTableAnnotationComposer(
            $db: $db,
            $table: $db.todoOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PointHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PointHistoryTable,
          PointHistoryData,
          $$PointHistoryTableFilterComposer,
          $$PointHistoryTableOrderingComposer,
          $$PointHistoryTableAnnotationComposer,
          $$PointHistoryTableCreateCompanionBuilder,
          $$PointHistoryTableUpdateCompanionBuilder,
          (PointHistoryData, $$PointHistoryTableReferences),
          PointHistoryData,
          PrefetchHooks Function({bool occurrenceId})
        > {
  $$PointHistoryTableTableManager(_$AppDatabase db, $PointHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PointHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PointHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PointHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<PointReason> reason = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int?> occurrenceId = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> purchaseId = const Value.absent(),
              }) => PointHistoryCompanion(
                id: id,
                amount: amount,
                reason: reason,
                date: date,
                occurrenceId: occurrenceId,
                itemId: itemId,
                createdAt: createdAt,
                purchaseId: purchaseId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required PointReason reason,
                required String date,
                Value<int?> occurrenceId = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                required DateTime createdAt,
                Value<String?> purchaseId = const Value.absent(),
              }) => PointHistoryCompanion.insert(
                id: id,
                amount: amount,
                reason: reason,
                date: date,
                occurrenceId: occurrenceId,
                itemId: itemId,
                createdAt: createdAt,
                purchaseId: purchaseId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PointHistoryTable, PointHistoryData>(table),
                  $$PointHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({occurrenceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (occurrenceId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.occurrenceId,
                                referencedTable: $$PointHistoryTableReferences
                                    ._occurrenceIdTable(db),
                                referencedColumn: $$PointHistoryTableReferences
                                    ._occurrenceIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PointHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PointHistoryTable,
      PointHistoryData,
      $$PointHistoryTableFilterComposer,
      $$PointHistoryTableOrderingComposer,
      $$PointHistoryTableAnnotationComposer,
      $$PointHistoryTableCreateCompanionBuilder,
      $$PointHistoryTableUpdateCompanionBuilder,
      (PointHistoryData, $$PointHistoryTableReferences),
      PointHistoryData,
      PrefetchHooks Function({bool occurrenceId})
    >;
typedef $$PetsTableCreateCompanionBuilder =
    PetsCompanion Function({
      Value<int> id,
      required String speciesId,
      required String name,
      Value<int> stage,
      Value<int> exp,
      required int mood,
      required int hunger,
      required DateTime lastUpdatedAt,
      Value<int> tapCount,
      Value<String?> tapDate,
      Value<DateTime?> lastTapGainAt,
      Value<String?> favoriteFoodId,
      Value<String?> favoriteBackgroundId,
      Value<bool> favoriteFoodKnown,
      Value<bool> favoriteBackgroundKnown,
      Value<String?> skinId,
      Value<String?> personality,
      Value<String?> favoriteCategoryId,
      Value<bool> favoriteCategoryKnown,
      Value<String?> affectionDate,
      Value<int> foodAffectionToday,
      Value<int> todoAffectionToday,
      Value<String?> lifeTime,
      Value<String?> lifeTimeChangedOn,
      Value<String?> accessoryId,
      Value<String?> cardFrameId,
      Value<String?> trailId,
      Value<String?> auraId,
      Value<String?> bubbleId,
      Value<String?> bedPropId,
    });
typedef $$PetsTableUpdateCompanionBuilder =
    PetsCompanion Function({
      Value<int> id,
      Value<String> speciesId,
      Value<String> name,
      Value<int> stage,
      Value<int> exp,
      Value<int> mood,
      Value<int> hunger,
      Value<DateTime> lastUpdatedAt,
      Value<int> tapCount,
      Value<String?> tapDate,
      Value<DateTime?> lastTapGainAt,
      Value<String?> favoriteFoodId,
      Value<String?> favoriteBackgroundId,
      Value<bool> favoriteFoodKnown,
      Value<bool> favoriteBackgroundKnown,
      Value<String?> skinId,
      Value<String?> personality,
      Value<String?> favoriteCategoryId,
      Value<bool> favoriteCategoryKnown,
      Value<String?> affectionDate,
      Value<int> foodAffectionToday,
      Value<int> todoAffectionToday,
      Value<String?> lifeTime,
      Value<String?> lifeTimeChangedOn,
      Value<String?> accessoryId,
      Value<String?> cardFrameId,
      Value<String?> trailId,
      Value<String?> auraId,
      Value<String?> bubbleId,
      Value<String?> bedPropId,
    });

final class $$PetsTableReferences
    extends BaseReferences<_$AppDatabase, $PetsTable, Pet> {
  $$PetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserProfileTable, List<UserProfileData>>
  _userProfileRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userProfile,
    aliasName: 'pets__id__user_profile__active_pet_id',
  );

  $$UserProfileTableProcessedTableManager get userProfileRefs {
    final manager = $$UserProfileTableTableManager(
      $_db,
      $_db.userProfile,
    ).filter((f) => f.activePetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_userProfileRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PetEventsTable, List<PetEvent>>
  _petEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.petEvents,
    aliasName: 'pets__id__pet_events__pet_id',
  );

  $$PetEventsTableProcessedTableManager get petEventsRefs {
    final manager = $$PetEventsTableTableManager(
      $_db,
      $_db.petEvents,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_petEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PetsTableFilterComposer extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exp => $composableBuilder(
    column: $table.exp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hunger => $composableBuilder(
    column: $table.hunger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUpdatedAt => $composableBuilder(
    column: $table.lastUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tapCount => $composableBuilder(
    column: $table.tapCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tapDate => $composableBuilder(
    column: $table.tapDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastTapGainAt => $composableBuilder(
    column: $table.lastTapGainAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get favoriteFoodId => $composableBuilder(
    column: $table.favoriteFoodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get favoriteBackgroundId => $composableBuilder(
    column: $table.favoriteBackgroundId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favoriteFoodKnown => $composableBuilder(
    column: $table.favoriteFoodKnown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favoriteBackgroundKnown => $composableBuilder(
    column: $table.favoriteBackgroundKnown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skinId => $composableBuilder(
    column: $table.skinId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get favoriteCategoryId => $composableBuilder(
    column: $table.favoriteCategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favoriteCategoryKnown => $composableBuilder(
    column: $table.favoriteCategoryKnown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get affectionDate => $composableBuilder(
    column: $table.affectionDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foodAffectionToday => $composableBuilder(
    column: $table.foodAffectionToday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get todoAffectionToday => $composableBuilder(
    column: $table.todoAffectionToday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lifeTime => $composableBuilder(
    column: $table.lifeTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lifeTimeChangedOn => $composableBuilder(
    column: $table.lifeTimeChangedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessoryId => $composableBuilder(
    column: $table.accessoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardFrameId => $composableBuilder(
    column: $table.cardFrameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trailId => $composableBuilder(
    column: $table.trailId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get auraId => $composableBuilder(
    column: $table.auraId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bubbleId => $composableBuilder(
    column: $table.bubbleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bedPropId => $composableBuilder(
    column: $table.bedPropId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userProfileRefs(
    Expression<bool> Function($$UserProfileTableFilterComposer f) f,
  ) {
    final $$UserProfileTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.activePetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableFilterComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> petEventsRefs(
    Expression<bool> Function($$PetEventsTableFilterComposer f) f,
  ) {
    final $$PetEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.petEvents,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetEventsTableFilterComposer(
            $db: $db,
            $table: $db.petEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PetsTableOrderingComposer extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exp => $composableBuilder(
    column: $table.exp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hunger => $composableBuilder(
    column: $table.hunger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUpdatedAt => $composableBuilder(
    column: $table.lastUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tapCount => $composableBuilder(
    column: $table.tapCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tapDate => $composableBuilder(
    column: $table.tapDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastTapGainAt => $composableBuilder(
    column: $table.lastTapGainAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get favoriteFoodId => $composableBuilder(
    column: $table.favoriteFoodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get favoriteBackgroundId => $composableBuilder(
    column: $table.favoriteBackgroundId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favoriteFoodKnown => $composableBuilder(
    column: $table.favoriteFoodKnown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favoriteBackgroundKnown => $composableBuilder(
    column: $table.favoriteBackgroundKnown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skinId => $composableBuilder(
    column: $table.skinId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get favoriteCategoryId => $composableBuilder(
    column: $table.favoriteCategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favoriteCategoryKnown => $composableBuilder(
    column: $table.favoriteCategoryKnown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get affectionDate => $composableBuilder(
    column: $table.affectionDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foodAffectionToday => $composableBuilder(
    column: $table.foodAffectionToday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get todoAffectionToday => $composableBuilder(
    column: $table.todoAffectionToday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifeTime => $composableBuilder(
    column: $table.lifeTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifeTimeChangedOn => $composableBuilder(
    column: $table.lifeTimeChangedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessoryId => $composableBuilder(
    column: $table.accessoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardFrameId => $composableBuilder(
    column: $table.cardFrameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trailId => $composableBuilder(
    column: $table.trailId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get auraId => $composableBuilder(
    column: $table.auraId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bubbleId => $composableBuilder(
    column: $table.bubbleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bedPropId => $composableBuilder(
    column: $table.bedPropId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get speciesId =>
      $composableBuilder(column: $table.speciesId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get exp =>
      $composableBuilder(column: $table.exp, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<int> get hunger =>
      $composableBuilder(column: $table.hunger, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUpdatedAt => $composableBuilder(
    column: $table.lastUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tapCount =>
      $composableBuilder(column: $table.tapCount, builder: (column) => column);

  GeneratedColumn<String> get tapDate =>
      $composableBuilder(column: $table.tapDate, builder: (column) => column);

  GeneratedColumn<DateTime> get lastTapGainAt => $composableBuilder(
    column: $table.lastTapGainAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get favoriteFoodId => $composableBuilder(
    column: $table.favoriteFoodId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get favoriteBackgroundId => $composableBuilder(
    column: $table.favoriteBackgroundId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favoriteFoodKnown => $composableBuilder(
    column: $table.favoriteFoodKnown,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favoriteBackgroundKnown => $composableBuilder(
    column: $table.favoriteBackgroundKnown,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skinId =>
      $composableBuilder(column: $table.skinId, builder: (column) => column);

  GeneratedColumn<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get favoriteCategoryId => $composableBuilder(
    column: $table.favoriteCategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favoriteCategoryKnown => $composableBuilder(
    column: $table.favoriteCategoryKnown,
    builder: (column) => column,
  );

  GeneratedColumn<String> get affectionDate => $composableBuilder(
    column: $table.affectionDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get foodAffectionToday => $composableBuilder(
    column: $table.foodAffectionToday,
    builder: (column) => column,
  );

  GeneratedColumn<int> get todoAffectionToday => $composableBuilder(
    column: $table.todoAffectionToday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lifeTime =>
      $composableBuilder(column: $table.lifeTime, builder: (column) => column);

  GeneratedColumn<String> get lifeTimeChangedOn => $composableBuilder(
    column: $table.lifeTimeChangedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessoryId => $composableBuilder(
    column: $table.accessoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cardFrameId => $composableBuilder(
    column: $table.cardFrameId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trailId =>
      $composableBuilder(column: $table.trailId, builder: (column) => column);

  GeneratedColumn<String> get auraId =>
      $composableBuilder(column: $table.auraId, builder: (column) => column);

  GeneratedColumn<String> get bubbleId =>
      $composableBuilder(column: $table.bubbleId, builder: (column) => column);

  GeneratedColumn<String> get bedPropId =>
      $composableBuilder(column: $table.bedPropId, builder: (column) => column);

  Expression<T> userProfileRefs<T extends Object>(
    Expression<T> Function($$UserProfileTableAnnotationComposer a) f,
  ) {
    final $$UserProfileTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userProfile,
      getReferencedColumn: (t) => t.activePetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfile,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> petEventsRefs<T extends Object>(
    Expression<T> Function($$PetEventsTableAnnotationComposer a) f,
  ) {
    final $$PetEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.petEvents,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.petEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PetsTable,
          Pet,
          $$PetsTableFilterComposer,
          $$PetsTableOrderingComposer,
          $$PetsTableAnnotationComposer,
          $$PetsTableCreateCompanionBuilder,
          $$PetsTableUpdateCompanionBuilder,
          (Pet, $$PetsTableReferences),
          Pet,
          PrefetchHooks Function({bool userProfileRefs, bool petEventsRefs})
        > {
  $$PetsTableTableManager(_$AppDatabase db, $PetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> speciesId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> stage = const Value.absent(),
                Value<int> exp = const Value.absent(),
                Value<int> mood = const Value.absent(),
                Value<int> hunger = const Value.absent(),
                Value<DateTime> lastUpdatedAt = const Value.absent(),
                Value<int> tapCount = const Value.absent(),
                Value<String?> tapDate = const Value.absent(),
                Value<DateTime?> lastTapGainAt = const Value.absent(),
                Value<String?> favoriteFoodId = const Value.absent(),
                Value<String?> favoriteBackgroundId = const Value.absent(),
                Value<bool> favoriteFoodKnown = const Value.absent(),
                Value<bool> favoriteBackgroundKnown = const Value.absent(),
                Value<String?> skinId = const Value.absent(),
                Value<String?> personality = const Value.absent(),
                Value<String?> favoriteCategoryId = const Value.absent(),
                Value<bool> favoriteCategoryKnown = const Value.absent(),
                Value<String?> affectionDate = const Value.absent(),
                Value<int> foodAffectionToday = const Value.absent(),
                Value<int> todoAffectionToday = const Value.absent(),
                Value<String?> lifeTime = const Value.absent(),
                Value<String?> lifeTimeChangedOn = const Value.absent(),
                Value<String?> accessoryId = const Value.absent(),
                Value<String?> cardFrameId = const Value.absent(),
                Value<String?> trailId = const Value.absent(),
                Value<String?> auraId = const Value.absent(),
                Value<String?> bubbleId = const Value.absent(),
                Value<String?> bedPropId = const Value.absent(),
              }) => PetsCompanion(
                id: id,
                speciesId: speciesId,
                name: name,
                stage: stage,
                exp: exp,
                mood: mood,
                hunger: hunger,
                lastUpdatedAt: lastUpdatedAt,
                tapCount: tapCount,
                tapDate: tapDate,
                lastTapGainAt: lastTapGainAt,
                favoriteFoodId: favoriteFoodId,
                favoriteBackgroundId: favoriteBackgroundId,
                favoriteFoodKnown: favoriteFoodKnown,
                favoriteBackgroundKnown: favoriteBackgroundKnown,
                skinId: skinId,
                personality: personality,
                favoriteCategoryId: favoriteCategoryId,
                favoriteCategoryKnown: favoriteCategoryKnown,
                affectionDate: affectionDate,
                foodAffectionToday: foodAffectionToday,
                todoAffectionToday: todoAffectionToday,
                lifeTime: lifeTime,
                lifeTimeChangedOn: lifeTimeChangedOn,
                accessoryId: accessoryId,
                cardFrameId: cardFrameId,
                trailId: trailId,
                auraId: auraId,
                bubbleId: bubbleId,
                bedPropId: bedPropId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String speciesId,
                required String name,
                Value<int> stage = const Value.absent(),
                Value<int> exp = const Value.absent(),
                required int mood,
                required int hunger,
                required DateTime lastUpdatedAt,
                Value<int> tapCount = const Value.absent(),
                Value<String?> tapDate = const Value.absent(),
                Value<DateTime?> lastTapGainAt = const Value.absent(),
                Value<String?> favoriteFoodId = const Value.absent(),
                Value<String?> favoriteBackgroundId = const Value.absent(),
                Value<bool> favoriteFoodKnown = const Value.absent(),
                Value<bool> favoriteBackgroundKnown = const Value.absent(),
                Value<String?> skinId = const Value.absent(),
                Value<String?> personality = const Value.absent(),
                Value<String?> favoriteCategoryId = const Value.absent(),
                Value<bool> favoriteCategoryKnown = const Value.absent(),
                Value<String?> affectionDate = const Value.absent(),
                Value<int> foodAffectionToday = const Value.absent(),
                Value<int> todoAffectionToday = const Value.absent(),
                Value<String?> lifeTime = const Value.absent(),
                Value<String?> lifeTimeChangedOn = const Value.absent(),
                Value<String?> accessoryId = const Value.absent(),
                Value<String?> cardFrameId = const Value.absent(),
                Value<String?> trailId = const Value.absent(),
                Value<String?> auraId = const Value.absent(),
                Value<String?> bubbleId = const Value.absent(),
                Value<String?> bedPropId = const Value.absent(),
              }) => PetsCompanion.insert(
                id: id,
                speciesId: speciesId,
                name: name,
                stage: stage,
                exp: exp,
                mood: mood,
                hunger: hunger,
                lastUpdatedAt: lastUpdatedAt,
                tapCount: tapCount,
                tapDate: tapDate,
                lastTapGainAt: lastTapGainAt,
                favoriteFoodId: favoriteFoodId,
                favoriteBackgroundId: favoriteBackgroundId,
                favoriteFoodKnown: favoriteFoodKnown,
                favoriteBackgroundKnown: favoriteBackgroundKnown,
                skinId: skinId,
                personality: personality,
                favoriteCategoryId: favoriteCategoryId,
                favoriteCategoryKnown: favoriteCategoryKnown,
                affectionDate: affectionDate,
                foodAffectionToday: foodAffectionToday,
                todoAffectionToday: todoAffectionToday,
                lifeTime: lifeTime,
                lifeTimeChangedOn: lifeTimeChangedOn,
                accessoryId: accessoryId,
                cardFrameId: cardFrameId,
                trailId: trailId,
                auraId: auraId,
                bubbleId: bubbleId,
                bedPropId: bedPropId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PetsTable, Pet>(table),
                  $$PetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({userProfileRefs = false, petEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userProfileRefs) db.userProfile,
                    if (petEventsRefs) db.petEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (userProfileRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          UserProfileData,
                          $UserProfileTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._userProfileRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).userProfileRefs,
                          currentColumn: 'id',
                          referencedColumn: 'active_pet_id',
                          typedResults: items,
                        ),
                      if (petEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Pet,
                          $PetsTable,
                          PetEvent,
                          $PetEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._petEventsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).petEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PetsTable,
      Pet,
      $$PetsTableFilterComposer,
      $$PetsTableOrderingComposer,
      $$PetsTableAnnotationComposer,
      $$PetsTableCreateCompanionBuilder,
      $$PetsTableUpdateCompanionBuilder,
      (Pet, $$PetsTableReferences),
      Pet,
      PrefetchHooks Function({bool userProfileRefs, bool petEventsRefs})
    >;
typedef $$UserProfileTableCreateCompanionBuilder =
    UserProfileCompanion Function({
      Value<int> id,
      Value<int?> activePetId,
      Value<String?> lastProcessedDate,
      Value<bool> onboardingDone,
      Value<String?> equippedBackgroundId,
      Value<TextSizeSetting> textSize,
      Value<ThemeSetting> themeMode,
      Value<bool> notifyMorning,
      Value<int> notifyMorningMinute,
      Value<bool> notifyEvening,
      Value<int> notifyEveningMinute,
      Value<bool> notifyHabit,
      Value<int> notifyHabitMinute,
      Value<bool> notificationAsked,
      Value<String?> firstUsedDate,
      Value<DateTime?> cloudBackupAt,
      Value<bool> loginPromptShown,
      Value<bool> lockWallpaper,
      Value<bool> notifyPet,
      Value<bool> adsRemoved,
      Value<String?> titleId,
    });
typedef $$UserProfileTableUpdateCompanionBuilder =
    UserProfileCompanion Function({
      Value<int> id,
      Value<int?> activePetId,
      Value<String?> lastProcessedDate,
      Value<bool> onboardingDone,
      Value<String?> equippedBackgroundId,
      Value<TextSizeSetting> textSize,
      Value<ThemeSetting> themeMode,
      Value<bool> notifyMorning,
      Value<int> notifyMorningMinute,
      Value<bool> notifyEvening,
      Value<int> notifyEveningMinute,
      Value<bool> notifyHabit,
      Value<int> notifyHabitMinute,
      Value<bool> notificationAsked,
      Value<String?> firstUsedDate,
      Value<DateTime?> cloudBackupAt,
      Value<bool> loginPromptShown,
      Value<bool> lockWallpaper,
      Value<bool> notifyPet,
      Value<bool> adsRemoved,
      Value<String?> titleId,
    });

final class $$UserProfileTableReferences
    extends BaseReferences<_$AppDatabase, $UserProfileTable, UserProfileData> {
  $$UserProfileTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _activePetIdTable(_$AppDatabase db) =>
      db.pets.createAlias('user_profile__active_pet_id__pets__id');

  $$PetsTableProcessedTableManager? get activePetId {
    final $_column = $_itemColumn<int>('active_pet_id');
    if ($_column == null) return null;
    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activePetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserProfileTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastProcessedDate => $composableBuilder(
    column: $table.lastProcessedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equippedBackgroundId => $composableBuilder(
    column: $table.equippedBackgroundId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TextSizeSetting, TextSizeSetting, String>
  get textSize => $composableBuilder(
    column: $table.textSize,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemeSetting, ThemeSetting, String>
  get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get notifyMorning => $composableBuilder(
    column: $table.notifyMorning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notifyMorningMinute => $composableBuilder(
    column: $table.notifyMorningMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyEvening => $composableBuilder(
    column: $table.notifyEvening,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notifyEveningMinute => $composableBuilder(
    column: $table.notifyEveningMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyHabit => $composableBuilder(
    column: $table.notifyHabit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notifyHabitMinute => $composableBuilder(
    column: $table.notifyHabitMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationAsked => $composableBuilder(
    column: $table.notificationAsked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstUsedDate => $composableBuilder(
    column: $table.firstUsedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cloudBackupAt => $composableBuilder(
    column: $table.cloudBackupAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get loginPromptShown => $composableBuilder(
    column: $table.loginPromptShown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lockWallpaper => $composableBuilder(
    column: $table.lockWallpaper,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notifyPet => $composableBuilder(
    column: $table.notifyPet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get adsRemoved => $composableBuilder(
    column: $table.adsRemoved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleId => $composableBuilder(
    column: $table.titleId,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get activePetId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activePetId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfileTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastProcessedDate => $composableBuilder(
    column: $table.lastProcessedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equippedBackgroundId => $composableBuilder(
    column: $table.equippedBackgroundId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textSize => $composableBuilder(
    column: $table.textSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyMorning => $composableBuilder(
    column: $table.notifyMorning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifyMorningMinute => $composableBuilder(
    column: $table.notifyMorningMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyEvening => $composableBuilder(
    column: $table.notifyEvening,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifyEveningMinute => $composableBuilder(
    column: $table.notifyEveningMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyHabit => $composableBuilder(
    column: $table.notifyHabit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifyHabitMinute => $composableBuilder(
    column: $table.notifyHabitMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationAsked => $composableBuilder(
    column: $table.notificationAsked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstUsedDate => $composableBuilder(
    column: $table.firstUsedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cloudBackupAt => $composableBuilder(
    column: $table.cloudBackupAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get loginPromptShown => $composableBuilder(
    column: $table.loginPromptShown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lockWallpaper => $composableBuilder(
    column: $table.lockWallpaper,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notifyPet => $composableBuilder(
    column: $table.notifyPet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get adsRemoved => $composableBuilder(
    column: $table.adsRemoved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleId => $composableBuilder(
    column: $table.titleId,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get activePetId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activePetId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfileTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lastProcessedDate => $composableBuilder(
    column: $table.lastProcessedDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equippedBackgroundId => $composableBuilder(
    column: $table.equippedBackgroundId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TextSizeSetting, String> get textSize =>
      $composableBuilder(column: $table.textSize, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ThemeSetting, String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get notifyMorning => $composableBuilder(
    column: $table.notifyMorning,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notifyMorningMinute => $composableBuilder(
    column: $table.notifyMorningMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyEvening => $composableBuilder(
    column: $table.notifyEvening,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notifyEveningMinute => $composableBuilder(
    column: $table.notifyEveningMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyHabit => $composableBuilder(
    column: $table.notifyHabit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notifyHabitMinute => $composableBuilder(
    column: $table.notifyHabitMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationAsked => $composableBuilder(
    column: $table.notificationAsked,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstUsedDate => $composableBuilder(
    column: $table.firstUsedDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cloudBackupAt => $composableBuilder(
    column: $table.cloudBackupAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get loginPromptShown => $composableBuilder(
    column: $table.loginPromptShown,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lockWallpaper => $composableBuilder(
    column: $table.lockWallpaper,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notifyPet =>
      $composableBuilder(column: $table.notifyPet, builder: (column) => column);

  GeneratedColumn<bool> get adsRemoved => $composableBuilder(
    column: $table.adsRemoved,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleId =>
      $composableBuilder(column: $table.titleId, builder: (column) => column);

  $$PetsTableAnnotationComposer get activePetId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activePetId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfileTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfileTable,
          UserProfileData,
          $$UserProfileTableFilterComposer,
          $$UserProfileTableOrderingComposer,
          $$UserProfileTableAnnotationComposer,
          $$UserProfileTableCreateCompanionBuilder,
          $$UserProfileTableUpdateCompanionBuilder,
          (UserProfileData, $$UserProfileTableReferences),
          UserProfileData,
          PrefetchHooks Function({bool activePetId})
        > {
  $$UserProfileTableTableManager(_$AppDatabase db, $UserProfileTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfileTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfileTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfileTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> activePetId = const Value.absent(),
                Value<String?> lastProcessedDate = const Value.absent(),
                Value<bool> onboardingDone = const Value.absent(),
                Value<String?> equippedBackgroundId = const Value.absent(),
                Value<TextSizeSetting> textSize = const Value.absent(),
                Value<ThemeSetting> themeMode = const Value.absent(),
                Value<bool> notifyMorning = const Value.absent(),
                Value<int> notifyMorningMinute = const Value.absent(),
                Value<bool> notifyEvening = const Value.absent(),
                Value<int> notifyEveningMinute = const Value.absent(),
                Value<bool> notifyHabit = const Value.absent(),
                Value<int> notifyHabitMinute = const Value.absent(),
                Value<bool> notificationAsked = const Value.absent(),
                Value<String?> firstUsedDate = const Value.absent(),
                Value<DateTime?> cloudBackupAt = const Value.absent(),
                Value<bool> loginPromptShown = const Value.absent(),
                Value<bool> lockWallpaper = const Value.absent(),
                Value<bool> notifyPet = const Value.absent(),
                Value<bool> adsRemoved = const Value.absent(),
                Value<String?> titleId = const Value.absent(),
              }) => UserProfileCompanion(
                id: id,
                activePetId: activePetId,
                lastProcessedDate: lastProcessedDate,
                onboardingDone: onboardingDone,
                equippedBackgroundId: equippedBackgroundId,
                textSize: textSize,
                themeMode: themeMode,
                notifyMorning: notifyMorning,
                notifyMorningMinute: notifyMorningMinute,
                notifyEvening: notifyEvening,
                notifyEveningMinute: notifyEveningMinute,
                notifyHabit: notifyHabit,
                notifyHabitMinute: notifyHabitMinute,
                notificationAsked: notificationAsked,
                firstUsedDate: firstUsedDate,
                cloudBackupAt: cloudBackupAt,
                loginPromptShown: loginPromptShown,
                lockWallpaper: lockWallpaper,
                notifyPet: notifyPet,
                adsRemoved: adsRemoved,
                titleId: titleId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> activePetId = const Value.absent(),
                Value<String?> lastProcessedDate = const Value.absent(),
                Value<bool> onboardingDone = const Value.absent(),
                Value<String?> equippedBackgroundId = const Value.absent(),
                Value<TextSizeSetting> textSize = const Value.absent(),
                Value<ThemeSetting> themeMode = const Value.absent(),
                Value<bool> notifyMorning = const Value.absent(),
                Value<int> notifyMorningMinute = const Value.absent(),
                Value<bool> notifyEvening = const Value.absent(),
                Value<int> notifyEveningMinute = const Value.absent(),
                Value<bool> notifyHabit = const Value.absent(),
                Value<int> notifyHabitMinute = const Value.absent(),
                Value<bool> notificationAsked = const Value.absent(),
                Value<String?> firstUsedDate = const Value.absent(),
                Value<DateTime?> cloudBackupAt = const Value.absent(),
                Value<bool> loginPromptShown = const Value.absent(),
                Value<bool> lockWallpaper = const Value.absent(),
                Value<bool> notifyPet = const Value.absent(),
                Value<bool> adsRemoved = const Value.absent(),
                Value<String?> titleId = const Value.absent(),
              }) => UserProfileCompanion.insert(
                id: id,
                activePetId: activePetId,
                lastProcessedDate: lastProcessedDate,
                onboardingDone: onboardingDone,
                equippedBackgroundId: equippedBackgroundId,
                textSize: textSize,
                themeMode: themeMode,
                notifyMorning: notifyMorning,
                notifyMorningMinute: notifyMorningMinute,
                notifyEvening: notifyEvening,
                notifyEveningMinute: notifyEveningMinute,
                notifyHabit: notifyHabit,
                notifyHabitMinute: notifyHabitMinute,
                notificationAsked: notificationAsked,
                firstUsedDate: firstUsedDate,
                cloudBackupAt: cloudBackupAt,
                loginPromptShown: loginPromptShown,
                lockWallpaper: lockWallpaper,
                notifyPet: notifyPet,
                adsRemoved: adsRemoved,
                titleId: titleId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfileTable, UserProfileData>(table),
                  $$UserProfileTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activePetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (activePetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activePetId,
                                referencedTable: $$UserProfileTableReferences
                                    ._activePetIdTable(db),
                                referencedColumn: $$UserProfileTableReferences
                                    ._activePetIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserProfileTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfileTable,
      UserProfileData,
      $$UserProfileTableFilterComposer,
      $$UserProfileTableOrderingComposer,
      $$UserProfileTableAnnotationComposer,
      $$UserProfileTableCreateCompanionBuilder,
      $$UserProfileTableUpdateCompanionBuilder,
      (UserProfileData, $$UserProfileTableReferences),
      UserProfileData,
      PrefetchHooks Function({bool activePetId})
    >;
typedef $$OwnedItemsTableCreateCompanionBuilder =
    OwnedItemsCompanion Function({
      required String itemId,
      required ItemKind kind,
      required DateTime acquiredAt,
      Value<double?> placedX,
      Value<double?> placedY,
      Value<int> rowid,
    });
typedef $$OwnedItemsTableUpdateCompanionBuilder =
    OwnedItemsCompanion Function({
      Value<String> itemId,
      Value<ItemKind> kind,
      Value<DateTime> acquiredAt,
      Value<double?> placedX,
      Value<double?> placedY,
      Value<int> rowid,
    });

class $$OwnedItemsTableFilterComposer
    extends Composer<_$AppDatabase, $OwnedItemsTable> {
  $$OwnedItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ItemKind, ItemKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get placedX => $composableBuilder(
    column: $table.placedX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get placedY => $composableBuilder(
    column: $table.placedY,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OwnedItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $OwnedItemsTable> {
  $$OwnedItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get placedX => $composableBuilder(
    column: $table.placedX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get placedY => $composableBuilder(
    column: $table.placedY,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OwnedItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwnedItemsTable> {
  $$OwnedItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ItemKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get acquiredAt => $composableBuilder(
    column: $table.acquiredAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get placedX =>
      $composableBuilder(column: $table.placedX, builder: (column) => column);

  GeneratedColumn<double> get placedY =>
      $composableBuilder(column: $table.placedY, builder: (column) => column);
}

class $$OwnedItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwnedItemsTable,
          OwnedItem,
          $$OwnedItemsTableFilterComposer,
          $$OwnedItemsTableOrderingComposer,
          $$OwnedItemsTableAnnotationComposer,
          $$OwnedItemsTableCreateCompanionBuilder,
          $$OwnedItemsTableUpdateCompanionBuilder,
          (
            OwnedItem,
            BaseReferences<_$AppDatabase, $OwnedItemsTable, OwnedItem>,
          ),
          OwnedItem,
          PrefetchHooks Function()
        > {
  $$OwnedItemsTableTableManager(_$AppDatabase db, $OwnedItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnedItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnedItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnedItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<ItemKind> kind = const Value.absent(),
                Value<DateTime> acquiredAt = const Value.absent(),
                Value<double?> placedX = const Value.absent(),
                Value<double?> placedY = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnedItemsCompanion(
                itemId: itemId,
                kind: kind,
                acquiredAt: acquiredAt,
                placedX: placedX,
                placedY: placedY,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required ItemKind kind,
                required DateTime acquiredAt,
                Value<double?> placedX = const Value.absent(),
                Value<double?> placedY = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnedItemsCompanion.insert(
                itemId: itemId,
                kind: kind,
                acquiredAt: acquiredAt,
                placedX: placedX,
                placedY: placedY,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OwnedItemsTable, OwnedItem>(table),
                  BaseReferences<_$AppDatabase, $OwnedItemsTable, OwnedItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OwnedItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwnedItemsTable,
      OwnedItem,
      $$OwnedItemsTableFilterComposer,
      $$OwnedItemsTableOrderingComposer,
      $$OwnedItemsTableAnnotationComposer,
      $$OwnedItemsTableCreateCompanionBuilder,
      $$OwnedItemsTableUpdateCompanionBuilder,
      (OwnedItem, BaseReferences<_$AppDatabase, $OwnedItemsTable, OwnedItem>),
      OwnedItem,
      PrefetchHooks Function()
    >;
typedef $$StreakFreezesTableCreateCompanionBuilder =
    StreakFreezesCompanion Function({
      required String date,
      required DateTime usedAt,
      Value<int> rowid,
    });
typedef $$StreakFreezesTableUpdateCompanionBuilder =
    StreakFreezesCompanion Function({
      Value<String> date,
      Value<DateTime> usedAt,
      Value<int> rowid,
    });

class $$StreakFreezesTableFilterComposer
    extends Composer<_$AppDatabase, $StreakFreezesTable> {
  $$StreakFreezesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StreakFreezesTableOrderingComposer
    extends Composer<_$AppDatabase, $StreakFreezesTable> {
  $$StreakFreezesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StreakFreezesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StreakFreezesTable> {
  $$StreakFreezesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => column);
}

class $$StreakFreezesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StreakFreezesTable,
          StreakFreeze,
          $$StreakFreezesTableFilterComposer,
          $$StreakFreezesTableOrderingComposer,
          $$StreakFreezesTableAnnotationComposer,
          $$StreakFreezesTableCreateCompanionBuilder,
          $$StreakFreezesTableUpdateCompanionBuilder,
          (
            StreakFreeze,
            BaseReferences<_$AppDatabase, $StreakFreezesTable, StreakFreeze>,
          ),
          StreakFreeze,
          PrefetchHooks Function()
        > {
  $$StreakFreezesTableTableManager(_$AppDatabase db, $StreakFreezesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StreakFreezesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StreakFreezesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StreakFreezesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<DateTime> usedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StreakFreezesCompanion(
                date: date,
                usedAt: usedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                required DateTime usedAt,
                Value<int> rowid = const Value.absent(),
              }) => StreakFreezesCompanion.insert(
                date: date,
                usedAt: usedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StreakFreezesTable, StreakFreeze>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StreakFreezesTable,
                    StreakFreeze
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StreakFreezesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StreakFreezesTable,
      StreakFreeze,
      $$StreakFreezesTableFilterComposer,
      $$StreakFreezesTableOrderingComposer,
      $$StreakFreezesTableAnnotationComposer,
      $$StreakFreezesTableCreateCompanionBuilder,
      $$StreakFreezesTableUpdateCompanionBuilder,
      (
        StreakFreeze,
        BaseReferences<_$AppDatabase, $StreakFreezesTable, StreakFreeze>,
      ),
      StreakFreeze,
      PrefetchHooks Function()
    >;
typedef $$PetEventsTableCreateCompanionBuilder =
    PetEventsCompanion Function({
      Value<int> id,
      required int petId,
      required PetEventKind kind,
      Value<String?> value,
      required String date,
      required DateTime createdAt,
    });
typedef $$PetEventsTableUpdateCompanionBuilder =
    PetEventsCompanion Function({
      Value<int> id,
      Value<int> petId,
      Value<PetEventKind> kind,
      Value<String?> value,
      Value<String> date,
      Value<DateTime> createdAt,
    });

final class $$PetEventsTableReferences
    extends BaseReferences<_$AppDatabase, $PetEventsTable, PetEvent> {
  $$PetEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('pet_events__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<int>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PetEventsTableFilterComposer
    extends Composer<_$AppDatabase, $PetEventsTable> {
  $$PetEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PetEventKind, PetEventKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $PetEventsTable> {
  $$PetEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PetEventsTable> {
  $$PetEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PetEventKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PetEventsTable,
          PetEvent,
          $$PetEventsTableFilterComposer,
          $$PetEventsTableOrderingComposer,
          $$PetEventsTableAnnotationComposer,
          $$PetEventsTableCreateCompanionBuilder,
          $$PetEventsTableUpdateCompanionBuilder,
          (PetEvent, $$PetEventsTableReferences),
          PetEvent,
          PrefetchHooks Function({bool petId})
        > {
  $$PetEventsTableTableManager(_$AppDatabase db, $PetEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> petId = const Value.absent(),
                Value<PetEventKind> kind = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PetEventsCompanion(
                id: id,
                petId: petId,
                kind: kind,
                value: value,
                date: date,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int petId,
                required PetEventKind kind,
                Value<String?> value = const Value.absent(),
                required String date,
                required DateTime createdAt,
              }) => PetEventsCompanion.insert(
                id: id,
                petId: petId,
                kind: kind,
                value: value,
                date: date,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PetEventsTable, PetEvent>(table),
                  $$PetEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (petId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.petId,
                                referencedTable: $$PetEventsTableReferences
                                    ._petIdTable(db),
                                referencedColumn: $$PetEventsTableReferences
                                    ._petIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PetEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PetEventsTable,
      PetEvent,
      $$PetEventsTableFilterComposer,
      $$PetEventsTableOrderingComposer,
      $$PetEventsTableAnnotationComposer,
      $$PetEventsTableCreateCompanionBuilder,
      $$PetEventsTableUpdateCompanionBuilder,
      (PetEvent, $$PetEventsTableReferences),
      PetEvent,
      PrefetchHooks Function({bool petId})
    >;
typedef $$FoodStockTableCreateCompanionBuilder =
    FoodStockCompanion Function({
      required String foodId,
      required int count,
      Value<int> rowid,
    });
typedef $$FoodStockTableUpdateCompanionBuilder =
    FoodStockCompanion Function({
      Value<String> foodId,
      Value<int> count,
      Value<int> rowid,
    });

class $$FoodStockTableFilterComposer
    extends Composer<_$AppDatabase, $FoodStockTable> {
  $$FoodStockTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodStockTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodStockTable> {
  $$FoodStockTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get foodId => $composableBuilder(
    column: $table.foodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodStockTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodStockTable> {
  $$FoodStockTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get foodId =>
      $composableBuilder(column: $table.foodId, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$FoodStockTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodStockTable,
          FoodStockData,
          $$FoodStockTableFilterComposer,
          $$FoodStockTableOrderingComposer,
          $$FoodStockTableAnnotationComposer,
          $$FoodStockTableCreateCompanionBuilder,
          $$FoodStockTableUpdateCompanionBuilder,
          (
            FoodStockData,
            BaseReferences<_$AppDatabase, $FoodStockTable, FoodStockData>,
          ),
          FoodStockData,
          PrefetchHooks Function()
        > {
  $$FoodStockTableTableManager(_$AppDatabase db, $FoodStockTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodStockTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodStockTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodStockTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> foodId = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodStockCompanion(
                foodId: foodId,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String foodId,
                required int count,
                Value<int> rowid = const Value.absent(),
              }) => FoodStockCompanion.insert(
                foodId: foodId,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodStockTable, FoodStockData>(table),
                  BaseReferences<_$AppDatabase, $FoodStockTable, FoodStockData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodStockTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodStockTable,
      FoodStockData,
      $$FoodStockTableFilterComposer,
      $$FoodStockTableOrderingComposer,
      $$FoodStockTableAnnotationComposer,
      $$FoodStockTableCreateCompanionBuilder,
      $$FoodStockTableUpdateCompanionBuilder,
      (
        FoodStockData,
        BaseReferences<_$AppDatabase, $FoodStockTable, FoodStockData>,
      ),
      FoodStockData,
      PrefetchHooks Function()
    >;
typedef $$FootprintHistoryTableCreateCompanionBuilder =
    FootprintHistoryCompanion Function({
      Value<int> id,
      required int amount,
      required FootprintReason reason,
      required String refKey,
      required String date,
      required DateTime createdAt,
    });
typedef $$FootprintHistoryTableUpdateCompanionBuilder =
    FootprintHistoryCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<FootprintReason> reason,
      Value<String> refKey,
      Value<String> date,
      Value<DateTime> createdAt,
    });

class $$FootprintHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $FootprintHistoryTable> {
  $$FootprintHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FootprintReason, FootprintReason, String>
  get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FootprintHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $FootprintHistoryTable> {
  $$FootprintHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FootprintHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $FootprintHistoryTable> {
  $$FootprintHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FootprintReason, String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get refKey =>
      $composableBuilder(column: $table.refKey, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FootprintHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FootprintHistoryTable,
          FootprintHistoryData,
          $$FootprintHistoryTableFilterComposer,
          $$FootprintHistoryTableOrderingComposer,
          $$FootprintHistoryTableAnnotationComposer,
          $$FootprintHistoryTableCreateCompanionBuilder,
          $$FootprintHistoryTableUpdateCompanionBuilder,
          (
            FootprintHistoryData,
            BaseReferences<
              _$AppDatabase,
              $FootprintHistoryTable,
              FootprintHistoryData
            >,
          ),
          FootprintHistoryData,
          PrefetchHooks Function()
        > {
  $$FootprintHistoryTableTableManager(
    _$AppDatabase db,
    $FootprintHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FootprintHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FootprintHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FootprintHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<FootprintReason> reason = const Value.absent(),
                Value<String> refKey = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FootprintHistoryCompanion(
                id: id,
                amount: amount,
                reason: reason,
                refKey: refKey,
                date: date,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required FootprintReason reason,
                required String refKey,
                required String date,
                required DateTime createdAt,
              }) => FootprintHistoryCompanion.insert(
                id: id,
                amount: amount,
                reason: reason,
                refKey: refKey,
                date: date,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FootprintHistoryTable, FootprintHistoryData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $FootprintHistoryTable,
                    FootprintHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FootprintHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FootprintHistoryTable,
      FootprintHistoryData,
      $$FootprintHistoryTableFilterComposer,
      $$FootprintHistoryTableOrderingComposer,
      $$FootprintHistoryTableAnnotationComposer,
      $$FootprintHistoryTableCreateCompanionBuilder,
      $$FootprintHistoryTableUpdateCompanionBuilder,
      (
        FootprintHistoryData,
        BaseReferences<
          _$AppDatabase,
          $FootprintHistoryTable,
          FootprintHistoryData
        >,
      ),
      FootprintHistoryData,
      PrefetchHooks Function()
    >;
typedef $$WeeklyGoalsTableCreateCompanionBuilder =
    WeeklyGoalsCompanion Function({
      required String weekStart,
      required int target,
      Value<bool> adjusted,
      Value<DateTime?> achievedAt,
      Value<int> rowid,
    });
typedef $$WeeklyGoalsTableUpdateCompanionBuilder =
    WeeklyGoalsCompanion Function({
      Value<String> weekStart,
      Value<int> target,
      Value<bool> adjusted,
      Value<DateTime?> achievedAt,
      Value<int> rowid,
    });

class $$WeeklyGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $WeeklyGoalsTable> {
  $$WeeklyGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get adjusted => $composableBuilder(
    column: $table.adjusted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeeklyGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeklyGoalsTable> {
  $$WeeklyGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get adjusted => $composableBuilder(
    column: $table.adjusted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeeklyGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeklyGoalsTable> {
  $$WeeklyGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<bool> get adjusted =>
      $composableBuilder(column: $table.adjusted, builder: (column) => column);

  GeneratedColumn<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => column,
  );
}

class $$WeeklyGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeeklyGoalsTable,
          WeeklyGoal,
          $$WeeklyGoalsTableFilterComposer,
          $$WeeklyGoalsTableOrderingComposer,
          $$WeeklyGoalsTableAnnotationComposer,
          $$WeeklyGoalsTableCreateCompanionBuilder,
          $$WeeklyGoalsTableUpdateCompanionBuilder,
          (
            WeeklyGoal,
            BaseReferences<_$AppDatabase, $WeeklyGoalsTable, WeeklyGoal>,
          ),
          WeeklyGoal,
          PrefetchHooks Function()
        > {
  $$WeeklyGoalsTableTableManager(_$AppDatabase db, $WeeklyGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklyGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeklyGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeklyGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> weekStart = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<bool> adjusted = const Value.absent(),
                Value<DateTime?> achievedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklyGoalsCompanion(
                weekStart: weekStart,
                target: target,
                adjusted: adjusted,
                achievedAt: achievedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String weekStart,
                required int target,
                Value<bool> adjusted = const Value.absent(),
                Value<DateTime?> achievedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklyGoalsCompanion.insert(
                weekStart: weekStart,
                target: target,
                adjusted: adjusted,
                achievedAt: achievedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeeklyGoalsTable, WeeklyGoal>(table),
                  BaseReferences<_$AppDatabase, $WeeklyGoalsTable, WeeklyGoal>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeeklyGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeeklyGoalsTable,
      WeeklyGoal,
      $$WeeklyGoalsTableFilterComposer,
      $$WeeklyGoalsTableOrderingComposer,
      $$WeeklyGoalsTableAnnotationComposer,
      $$WeeklyGoalsTableCreateCompanionBuilder,
      $$WeeklyGoalsTableUpdateCompanionBuilder,
      (
        WeeklyGoal,
        BaseReferences<_$AppDatabase, $WeeklyGoalsTable, WeeklyGoal>,
      ),
      WeeklyGoal,
      PrefetchHooks Function()
    >;
typedef $$AchievementsTableCreateCompanionBuilder =
    AchievementsCompanion Function({
      required String id,
      required DateTime achievedAt,
      Value<int> rowid,
    });
typedef $$AchievementsTableUpdateCompanionBuilder =
    AchievementsCompanion Function({
      Value<String> id,
      Value<DateTime> achievedAt,
      Value<int> rowid,
    });

class $$AchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementsTable> {
  $$AchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => column,
  );
}

class $$AchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementsTable,
          Achievement,
          $$AchievementsTableFilterComposer,
          $$AchievementsTableOrderingComposer,
          $$AchievementsTableAnnotationComposer,
          $$AchievementsTableCreateCompanionBuilder,
          $$AchievementsTableUpdateCompanionBuilder,
          (
            Achievement,
            BaseReferences<_$AppDatabase, $AchievementsTable, Achievement>,
          ),
          Achievement,
          PrefetchHooks Function()
        > {
  $$AchievementsTableTableManager(_$AppDatabase db, $AchievementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> achievedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsCompanion(
                id: id,
                achievedAt: achievedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime achievedAt,
                Value<int> rowid = const Value.absent(),
              }) => AchievementsCompanion.insert(
                id: id,
                achievedAt: achievedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AchievementsTable, Achievement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AchievementsTable,
                    Achievement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementsTable,
      Achievement,
      $$AchievementsTableFilterComposer,
      $$AchievementsTableOrderingComposer,
      $$AchievementsTableAnnotationComposer,
      $$AchievementsTableCreateCompanionBuilder,
      $$AchievementsTableUpdateCompanionBuilder,
      (
        Achievement,
        BaseReferences<_$AppDatabase, $AchievementsTable, Achievement>,
      ),
      Achievement,
      PrefetchHooks Function()
    >;
typedef $$DexSeenTableCreateCompanionBuilder =
    DexSeenCompanion Function({
      required String speciesId,
      required String kind,
      required String value,
      required DateTime seenAt,
      Value<int> rowid,
    });
typedef $$DexSeenTableUpdateCompanionBuilder =
    DexSeenCompanion Function({
      Value<String> speciesId,
      Value<String> kind,
      Value<String> value,
      Value<DateTime> seenAt,
      Value<int> rowid,
    });

class $$DexSeenTableFilterComposer
    extends Composer<_$AppDatabase, $DexSeenTable> {
  $$DexSeenTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DexSeenTableOrderingComposer
    extends Composer<_$AppDatabase, $DexSeenTable> {
  $$DexSeenTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DexSeenTableAnnotationComposer
    extends Composer<_$AppDatabase, $DexSeenTable> {
  $$DexSeenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get speciesId =>
      $composableBuilder(column: $table.speciesId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get seenAt =>
      $composableBuilder(column: $table.seenAt, builder: (column) => column);
}

class $$DexSeenTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DexSeenTable,
          DexSeenData,
          $$DexSeenTableFilterComposer,
          $$DexSeenTableOrderingComposer,
          $$DexSeenTableAnnotationComposer,
          $$DexSeenTableCreateCompanionBuilder,
          $$DexSeenTableUpdateCompanionBuilder,
          (
            DexSeenData,
            BaseReferences<_$AppDatabase, $DexSeenTable, DexSeenData>,
          ),
          DexSeenData,
          PrefetchHooks Function()
        > {
  $$DexSeenTableTableManager(_$AppDatabase db, $DexSeenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DexSeenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DexSeenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DexSeenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> speciesId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> seenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DexSeenCompanion(
                speciesId: speciesId,
                kind: kind,
                value: value,
                seenAt: seenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String speciesId,
                required String kind,
                required String value,
                required DateTime seenAt,
                Value<int> rowid = const Value.absent(),
              }) => DexSeenCompanion.insert(
                speciesId: speciesId,
                kind: kind,
                value: value,
                seenAt: seenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DexSeenTable, DexSeenData>(table),
                  BaseReferences<_$AppDatabase, $DexSeenTable, DexSeenData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DexSeenTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DexSeenTable,
      DexSeenData,
      $$DexSeenTableFilterComposer,
      $$DexSeenTableOrderingComposer,
      $$DexSeenTableAnnotationComposer,
      $$DexSeenTableCreateCompanionBuilder,
      $$DexSeenTableUpdateCompanionBuilder,
      (DexSeenData, BaseReferences<_$AppDatabase, $DexSeenTable, DexSeenData>),
      DexSeenData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TodosTableTableManager get todos =>
      $$TodosTableTableManager(_db, _db.todos);
  $$ChecklistItemsTableTableManager get checklistItems =>
      $$ChecklistItemsTableTableManager(_db, _db.checklistItems);
  $$TodoOccurrencesTableTableManager get todoOccurrences =>
      $$TodoOccurrencesTableTableManager(_db, _db.todoOccurrences);
  $$PointHistoryTableTableManager get pointHistory =>
      $$PointHistoryTableTableManager(_db, _db.pointHistory);
  $$PetsTableTableManager get pets => $$PetsTableTableManager(_db, _db.pets);
  $$UserProfileTableTableManager get userProfile =>
      $$UserProfileTableTableManager(_db, _db.userProfile);
  $$OwnedItemsTableTableManager get ownedItems =>
      $$OwnedItemsTableTableManager(_db, _db.ownedItems);
  $$StreakFreezesTableTableManager get streakFreezes =>
      $$StreakFreezesTableTableManager(_db, _db.streakFreezes);
  $$PetEventsTableTableManager get petEvents =>
      $$PetEventsTableTableManager(_db, _db.petEvents);
  $$FoodStockTableTableManager get foodStock =>
      $$FoodStockTableTableManager(_db, _db.foodStock);
  $$FootprintHistoryTableTableManager get footprintHistory =>
      $$FootprintHistoryTableTableManager(_db, _db.footprintHistory);
  $$WeeklyGoalsTableTableManager get weeklyGoals =>
      $$WeeklyGoalsTableTableManager(_db, _db.weeklyGoals);
  $$AchievementsTableTableManager get achievements =>
      $$AchievementsTableTableManager(_db, _db.achievements);
  $$DexSeenTableTableManager get dexSeen =>
      $$DexSeenTableTableManager(_db, _db.dexSeen);
}
