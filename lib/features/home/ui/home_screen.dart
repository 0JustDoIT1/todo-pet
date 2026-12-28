import '../../shop/domain/theme_set_rules.dart';
import '../../shop/domain/pet_wear.dart';
import '../../shop/ui/card_frame.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/day_change_watcher.dart';
import '../../../core/ui/main_tab.dart';
import '../../../core/text/josa.dart';
import '../../account/data/cloud_backup_service.dart';
import '../../account/ui/account_section.dart';
import '../../pet/data/dex_service.dart';
import '../../pet/data/pet_service.dart';
import '../../pet/domain/behavior_rules.dart';
import '../../pet/domain/pet_rules.dart';
import '../../pet/domain/foods.dart';
import '../../pet/domain/life_time_rules.dart';
import '../../pet/domain/pet_expression_rules.dart';
import '../../pet/ui/diary_screen.dart';
import '../domain/day_phase.dart';
import 'day_tint.dart';
import '../../pet/ui/feed_sheet.dart';
import '../../pet/ui/my_pets_screen.dart';
import '../../pet/ui/pet_actions.dart';
import '../../pet/ui/pet_picker_sheet.dart';
import '../../pet/ui/pet_providers.dart';
import '../../pet/ui/pet_roamer.dart';
import '../../pet/ui/pet_sprite.dart';
import '../../pet/ui/stat_bar.dart';
import '../../points/data/point_service.dart';
import '../../rewards/ui/reward_providers.dart';
import '../../rewards/ui/reward_widgets.dart';
import '../../shop/data/item_service.dart';
import '../../shop/domain/shop_items.dart';
import '../../shop/ui/shop_providers.dart';
import '../../todo/domain/categories.dart';
import '../../todo/ui/todo_providers.dart';
import '../../todo/ui/todo_screen.dart' show addTodo;
import '../../stats/ui/stats_screen.dart';
import '../../store/ui/point_shop_sheet.dart';
import 'theme_ambience.dart';
import 'decor_layer.dart';
import 'room_background.dart';

/// 홈 (PRD 7장): 화면을 채우는 넓은 방 위에 돌아다니는 활성 펫(감정 아이콘), 상태 카드,
/// 오늘 할일 요약과 그 오른쪽 돌보기·꾸미기 동그라미.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// 홈 안내(스낵바)를 띄우는 아래 여백. '오늘 할 일' 줄(돌보기·꾸미기 52dp + 아래 12)을
  /// 가리지 않게 그 위에 띄운다.
  static const _snackBarBottom = 76.0;

  @override
  Widget build(BuildContext context) {
    // 홈 전용 안내 자리: 홈에서 띄운 스낵바는 이 탭의 Scaffold에만, 줄 위에 보인다.
    final theme = Theme.of(context);
    return ScaffoldMessenger(
      child: Theme(
        data: theme.copyWith(
          snackBarTheme: theme.snackBarTheme.copyWith(
            insetPadding: const EdgeInsets.fromLTRB(16, 5, 16, _snackBarBottom),
          ),
        ),
        child: const _HomeBody(),
      ),
    );
  }
}

class _HomeBody extends ConsumerStatefulWidget {
  const _HomeBody();

  @override
  ConsumerState<_HomeBody> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<_HomeBody> {
  Timer? _ticker;
  Timer? _idleTimer;
  final _random = math.Random();
  int _jump = 0;

  /// 먹이를 줄 때(배부름 모션), 오늘 할 일을 다 끝냈을 때(축하 모션) 올린다 (PRD 3.18).
  int _full = 0;
  FeedShow? _feedShow;
  int _celebrate = 0;

  /// 축하 모션을 보낸 날. 하루 한 번만 보낸다.
  String? _celebratedDate;
  bool _decorating = false;

  /// 꾸미는 중 옮기고 있는 소품. 있으면 패널을 숨기고 그 소품만 끌 수 있다.
  String? _movingPropId;
  Emote? _emote;
  int _emoteSignal = 0;

  /// 마지막으로 쓰다듬거나 먹이를 준 시각. 그 뒤 잠깐은 가만히 있을 때 아이콘을 띄우지 않는다
  /// (반응 아이콘 바로 뒤에 엉뚱한 아이콘이 끼어들지 않게).
  DateTime _lastInteraction = DateTime.fromMillisecondsSinceEpoch(0);
  static const _idleQuietAfterInteraction = Duration(seconds: 15);

  bool _checkingRoom = false;

  /// 지금까지 본 오늘 끝낸 할일 id. 새로 끝낸 할일을 알아내려고 둔다 (PRD 3.12).
  Set<int>? _doneIds;

  /// 홈에 돌아오면 반응할, 새로 끝낸 할일들의 카테고리 (PRD 3.22).
  final _newlyDone = <String?>[];
  bool _cheering = false;

  /// 마지막으로 반응할 때 본 오늘 적립 포인트. 홈으로 돌아올 때 '+NP'를 날리는 기준.
  int? _earnedSeen;
  String? _earnedDate;

  /// '+NP'가 출발하는 '오늘 할 일' 줄과 도착하는 포인트 칩.
  final _summaryKey = GlobalKey();
  final _pointKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // 할 일을 끝내면 홈에서 펫이 반응한다 (PRD 3.22, 좋아하는 할일은 3.12).
    // 다른 탭에서 끝냈으면 홈으로 돌아왔을 때. 앱을 열 때 이미 끝나 있던 할일은 세지 않는다.
    final openedOn = dateKey(ref.read(nowProvider)());
    ref.read(pointServiceProvider).todayEarned().then((v) {
      if (_earnedSeen != null) return;
      _earnedSeen = v;
      _earnedDate = openedOn;
    });
    ref.listenManual(todayTodosProvider, (_, next) {
      final todos = next.value;
      if (todos == null) return;
      final done = {
        for (final t in todos)
          if (t.isCompleted) t.todo.id: t.todo.categoryId,
      };
      final seen = _doneIds;
      _doneIds = done.keys.toSet();
      if (seen == null) return;
      _newlyDone.addAll([
        for (final e in done.entries)
          if (!seen.contains(e.key)) e.value,
      ]);
      _reactToCompletions();
    }, fireImmediately: true);
    ref.listenManual(mainTabProvider, (_, tab) {
      if (tab != MainTab.home) return;
      _reactToCompletions();
      _announceRewards();
    });
    // 테마 방에서 지낸 날을 일기에 남긴다 (PRD 3.33). 펫·날짜마다 한 번만 남는다.
    // 배경을 바꿀 때, 펫을 다시 읽을 때(1분마다·자정·펫 교체) 확인한다.
    void noteRoom() {
      final bg = ref.read(equippedBackgroundProvider).value;
      if (bg != null) unawaited(ref.read(petServiceProvider).noteRoomTheme(bg));
    }

    ref.listenManual(
      equippedBackgroundProvider,
      (_, _) => noteRoom(),
      fireImmediately: true,
    );
    // 함께하는 펫이 지금 방을 좋아하는데 아직 몰랐으면 홈에서 알려준다 (PRD 3.12).
    // 온보딩 직후·업데이트로 취향이 생긴 펫·펫 교체 뒤 모두 여기서 한 번에 처리한다.
    ref.listenManual(activePetProvider, (_, next) {
      noteRoom();
      final view = next.value;
      if (view != null && !view.pet.favoriteBackgroundKnown) {
        _announceFavoriteRoom();
      }
    }, fireImmediately: true);
    // 쓴 지 3일째에 로그인 안내를 한 번 띄운다 (PRD 3.17). 처음 쓴 날 기록·자동 백업이
    // 끝난 뒤(앱을 열 때·다시 열 때·자정) 확인한다.
    ref.listenManual(cloudAutoBackupProvider, (_, next) {
      if (next is AsyncData) {
        _maybeAskLogin();
        // 처음 쓴 날을 채운 뒤 주간 목표·미션·업적을 확인한다 (PRD 3.23~3.25).
        ref.read(rewardCheckProvider.notifier).check();
        unawaited(_adaptRhythm());
      }
    }, fireImmediately: true);
    // 새로 받은 보상은 홈에 있을 때 알려 준다.
    ref.listenManual(rewardCheckProvider, (_, next) {
      if (next.isNotEmpty) _announceRewards();
    });
    // 배고픔·기분은 시간에 따라 줄어서 1분마다 다시 계산한다.
    _ticker = Timer.periodic(
      const Duration(minutes: 1),
      (_) => ref.invalidate(activePetProvider),
    );
    // 가만히 있을 때도 가끔 감정 아이콘을 띄운다(배고프면 밥그릇, 밤이면 Zzz).
    // 우울할 때는 표정으로 보여주고 아이콘은 띄우지 않는다.
    _idleTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      final view = ref.read(activePetProvider).value;
      if (view == null || view.expression == PetExpression.sad) return;
      if (DateTime.now().difference(_lastInteraction) <
          _idleQuietAfterInteraction) {
        return;
      }
      if (_random.nextDouble() < 0.4) return;
      _showEmote(
        EmoteTrigger.idle,
        stage: view.pet.stage,
        hungry: view.expression == PetExpression.hungry,
      );
    });
  }

  bool _askingLogin = false;

  Future<void> _maybeAskLogin() async {
    if (_askingLogin) return;
    _askingLogin = true;
    try {
      final cloud = ref.read(cloudBackupServiceProvider);
      if (!await cloud.loginPromptDue() || !mounted) return;
      await cloud.markLoginPromptShown();
      if (!mounted) return;
      final login = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('데이터를 지켜 둘까요?'),
          content: const Text(
            'Google로 로그인하면 하루 한 번 백업해 둬서 휴대폰을 바꿔도 되살릴 수 있어요. '
            '나중에 설정에서도 할 수 있어요.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('나중에'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('로그인'),
            ),
          ],
        ),
      );
      if (login == true && mounted) await signInFlow(context, ref);
    } catch (e) {
      debugPrint('로그인 안내 실패: ${e.runtimeType}');
    } finally {
      _askingLogin = false;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _idleTimer?.cancel();
    super.dispose();
  }

  void _showEmote(
    EmoteTrigger trigger, {
    required int stage,
    bool hungry = false,
  }) {
    if (!mounted) return;
    setState(() {
      _emote = PetExpressionRules.emoteFor(
        trigger,
        stage: stage,
        hungry: hungry,
        night: PetExpressionRules.isNight(ref.read(nowProvider)().hour),
        roll: _random.nextInt(100),
      );
      _emoteSignal++;
    });
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _tap(PetView view) async {
    _lastInteraction = DateTime.now();
    setState(() => _jump++);
    try {
      final gained = await ref.read(petServiceProvider).tap();
      _showEmote(
        gained ? EmoteTrigger.tapGain : EmoteTrigger.tapNoGain,
        stage: view.pet.stage,
      );
    } on AppException catch (e) {
      _toast(e.message);
    }
    ref.invalidate(activePetProvider);
  }

  Future<void> _feed(PetView pet) async {
    final stock = await ref.read(foodStockProvider.future);
    if (!mounted) return;
    final choice = await showFeedSheet(
      context,
      stock: stock,
      full: !PetRules.canFeed(pet.stats),
      stage: pet.pet.stage,
    );
    if (choice == null || !mounted) return;
    final FoodItem food;
    switch (choice) {
      case GoBuyFood():
        // 가진 먹이가 없으면 상점 먹이 탭으로 (PRD 3.5)
        ref.read(shopTabRequestProvider.notifier).open(0);
        ref.read(mainTabProvider.notifier).select(MainTab.shop);
        return;
      case FeedFood(food: final f):
        food = f;
    }
    final stage = pet.pet.stage;
    final result = await feedPet(context, ref, food);
    if (result == null || !mounted) return;
    _lastInteraction = DateTime.now();
    setState(() {
      // 펫 앞에 먹이가 나타나 먹고, 다 먹으면 오른 수치가 떠오른다 (PRD 3.5).
      _feedShow = (
        food: FoodIcon(food, stage: stage, size: 40),
        hunger: result.hungerGain,
        affection: result.affectionGain,
        // 등급마다 다른 반응 (PRD 3.31)
        reaction: switch (food.tier) {
          'special' => FeedReaction.delight,
          'snack' => FeedReaction.happy,
          _ => FeedReaction.plain,
        },
      );
      _jump++;
      _full++;
    });
    // 감정 아이콘은 다 먹은 뒤에 띄운다.
    await Future<void>.delayed(const Duration(milliseconds: 1900));
    if (!mounted) return;
    _showEmote(
      result.grewUp
          ? EmoteTrigger.grewUp
          : result.favorite || result.themeRoom
          ? EmoteTrigger.fedFavorite
          : switch (food.tier) {
              'special' => EmoteTrigger.fedSpecial,
              'snack' => EmoteTrigger.fedSnack,
              _ => EmoteTrigger.fed,
            },
      stage: result.view.pet.stage,
    );
    unawaited(ref.read(rewardCheckProvider.notifier).check());
  }

  /// 생활 리듬 맞추기 (PRD 3.26): 함께하는 펫의 시간대가 바뀌었으면 알려 준다.
  Future<void> _adaptRhythm() async {
    final changed = await ref.read(petServiceProvider).adaptRhythm();
    if (changed == null || !mounted) return;
    ref.invalidate(activePetProvider);
    ref.invalidate(ownedPetsProvider);
    _toast(
      '${Josa.subject(changed.petName)} '
      '${RhythmRules.typeLabel(changed.lifeTime)}이 됐어요!',
    );
  }

  /// 새로 받은 주간 목표·미션·업적·우정 레벨 발자국을 알려 준다 (PRD 3.23~3.25).
  /// 주간 목표를 달성했으면 펫이 축하 모션을 한다. 다른 탭에 있으면 홈으로 올 때.
  void _announceRewards() {
    if (!mounted || ref.read(mainTabProvider) != MainTab.home) return;
    if (ref.read(rewardCheckProvider).isEmpty) return;
    final results = ref.read(rewardCheckProvider.notifier).take();
    final view = ref.read(activePetProvider).value;
    if (results.any((r) => r.weeklyAchieved) && view != null) {
      _lastInteraction = DateTime.now();
      setState(() => _celebrate++);
      _showEmote(EmoteTrigger.completedBig, stage: view.pet.stage);
    }
    _toast(rewardMessage(results));
  }

  Future<void> _pickPet() async {
    final choice = await showPetPicker(context);
    if (choice == null) return;
    try {
      await ref
          .read(petServiceProvider)
          .create(speciesId: choice.speciesId, name: choice.name);
    } on AppException catch (e) {
      _toast(e.message);
    }
    ref.invalidate(activePetProvider);
    ref.invalidate(ownedPetsProvider);
  }

  /// 새로 끝낸 할 일에 펫이 반응한다 (PRD 3.22). 1개는 하트, 2개 이상은 반짝임 + 콩콩 두 번,
  /// 좋아하는 카테고리면 큰 하트(처음이면 알려 줌, 3.12), 펫의 생활 시간대면 반짝임을 더한다.
  /// 오늘 적립 포인트가 늘었으면 '+NP'를 '오늘 할 일' 줄에서 포인트 칩으로 날린다.
  /// 생활 시간대는 홈에서 반응하는 지금 시각으로 본다.
  Future<void> _reactToCompletions() async {
    if (_cheering || _newlyDone.isEmpty) return;
    if (ref.read(mainTabProvider) != MainTab.home) return;
    final view = ref.read(activePetProvider).value;
    if (view == null) return;
    _cheering = true;
    try {
      final categories = [..._newlyDone];
      _newlyDone.clear();
      final favorite = await ref
          .read(petServiceProvider)
          .favoriteCategoryDone(categories);
      final earned = await ref.read(pointServiceProvider).todayEarned();
      final today = dateKey(ref.read(nowProvider)());
      // 날짜가 바뀌었으면 오늘 적립은 0부터 다시 센다.
      final seen = _earnedDate == null
          ? earned
          : _earnedDate == today
          ? (_earnedSeen ?? earned)
          : 0;
      final gained = earned - seen;
      _earnedSeen = earned;
      _earnedDate = today;
      if (!mounted) return;

      final stage = view.pet.stage;
      final now = ref.read(nowProvider)();
      final inLifeTime =
          LifeTimeRules.at(now.hour) ==
          LifeTimeRules.of(
            speciesId: view.pet.speciesId,
            stored: view.pet.lifeTime,
          );
      final many = categories.length >= 2;
      _lastInteraction = DateTime.now();
      setState(() => _jump++);
      if (many) {
        Timer(const Duration(milliseconds: 550), () {
          if (mounted) setState(() => _jump++);
        });
      }
      _showEmote(
        favorite != null
            ? EmoteTrigger.fedFavorite
            : many || inLifeTime
            ? EmoteTrigger.completedBig
            : EmoteTrigger.completed,
        stage: stage,
      );
      // 좋아하는 할일이면서 생활 시간대면 반짝임을 한 번 더
      if (favorite != null && inLifeTime && stage >= 3) {
        Timer(const Duration(milliseconds: 1400), () {
          if (mounted) _showEmote(EmoteTrigger.completedBig, stage: stage);
        });
      }
      if (gained > 0) _flyPoints(gained);
      if (favorite == null || !favorite.discovered) return;
      ref.invalidate(activePetProvider);
      ref.invalidate(ownedPetsProvider);
      final category = categoryById(favorite.categoryId)?.name ?? '';
      _toast('${Josa.topic(favorite.petName)} $category 할 일을 정말 좋아해요!');
    } finally {
      _cheering = false;
    }
  }

  /// '+NP'를 '오늘 할 일' 줄에서 포인트 칩으로 날린다 (PRD 3.22).
  void _flyPoints(int amount) {
    final overlay = Overlay.maybeOf(context);
    final from = _centerOf(_summaryKey);
    final to = _centerOf(_pointKey);
    if (overlay == null || from == null || to == null) return;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => FlyingPoints(
        amount: amount,
        from: from,
        to: to,
        onDone: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  Offset? _centerOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  Future<void> _announceFavoriteRoom() async {
    if (_checkingRoom) return;
    _checkingRoom = true;
    try {
      final name = await ref
          .read(petServiceProvider)
          .discoverFavoriteBackground();
      if (name == null || !mounted) return;
      ref.invalidate(activePetProvider);
      ref.invalidate(ownedPetsProvider);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${Josa.topic(name)} 이 방을 정말 좋아해요!')),
        );
      final view = ref.read(activePetProvider).value;
      _showEmote(EmoteTrigger.fedFavorite, stage: view?.pet.stage ?? 1);
    } finally {
      _checkingRoom = false;
    }
  }

  /// 오늘 할 일이 있고 모두 끝냈으면 하루 한 번 축하 모션을 보낸다 (PRD 3.18).
  /// 보냈다는 기록은 펫 이벤트로 남겨 앱을 다시 켜도 같은 날 또 보내지 않는다.
  void _watchCelebrate() {
    // 펫이 방에 올라온 뒤에만 보낸다. 펫보다 먼저 보내면 펫 위젯이 생기기 전이라 신호를 놓친다.
    if (ref.watch(activePetProvider).value == null) return;
    final todos = ref.watch(todayTodosProvider).value;
    if (todos == null || todos.isEmpty || !todos.every((t) => t.isCompleted)) {
      return;
    }
    final today = dateKey(ref.read(nowProvider)());
    if (_celebratedDate == today) return;
    _celebratedDate = today;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final first = await ref.read(petServiceProvider).celebrateToday();
      if (first && mounted) setState(() => _celebrate++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(activePetProvider);
    final balance = ref.watch(balanceProvider).value;
    final background =
        ref.watch(equippedBackgroundProvider).value ?? defaultBackgroundId;
    // 낮밤 (PRD 3.14). 1분마다 펫을 다시 읽을 때 함께 다시 그려 시간대가 바뀐다.
    final phase = DayPhaseRules.at(ref.watch(nowProvider)());
    // 밤 그림이 있는 배경은 밤에 그 그림으로 바꾸고 덮는 색을 옅게 한다 (PRD 3.33).
    final nightArt = DayPhaseRules.usesNightArt(phase, background);
    final tint = dayTint(phase, nightArt: nightArt);
    _watchCelebrate();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(balance: balance, pointKey: _pointKey),
            // 방은 맨 위 줄 아래부터 그린다. 화면 폭에 맞춰 그려서 좌우가 잘리지 않고,
            // 창문이 맨 위 줄에 가리지 않는다 (room_background.dart).
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RoomBackground(
                      backgroundId: background,
                      night: nightArt,
                    ),
                  ),
                  // 테마 방 분위기 (PRD 3.33)
                  if (AmbienceRules.of(background) case final ambience?)
                    Positioned.fill(
                      child: ThemeAmbience(
                        key: ValueKey(background),
                        ambience: ambience,
                      ),
                    ),
                  if (tint != null)
                    Positioned.fill(child: DayTintLayer(color: tint)),
                  Column(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: pet.when(
                                loading: () => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                error: (e, _) =>
                                    Center(child: Text('펫을 불러오지 못했어요: $e')),
                                data: (view) => view == null
                                    ? _NoPet(onPick: _pickPet)
                                    : _petStage(view, tint),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 오늘 할 일 줄 오른쪽에 돌보기·꾸미기. 바닥(펫·소품 영역) 밖이라
                      // 방을 가리지 않고, 소품도 이 줄에는 놓이지 않는다.
                      _HiddenWhile(
                        hidden: _decorating,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const MissionStrip(),
                              Row(
                                spacing: 8,
                                children: [
                                  Expanded(
                                    child: _TodaySummary(key: _summaryKey),
                                  ),
                                  if (pet.value != null) ...[
                                    _RoundButton(
                                      label: '돌보기',
                                      color: context.palette.butter,
                                      icon: FoodIcon(
                                        foods.first,
                                        stage: pet.value!.pet.stage,
                                        size: 30,
                                      ),
                                      // 가진 먹이 개수 합 (PRD 3.5)
                                      badge: ref
                                          .watch(foodStockProvider)
                                          .value
                                          ?.values
                                          .fold<int>(0, (a, b) => a + b),
                                      onTap: () => _feed(pet.value!),
                                    ),
                                    _RoundButton(
                                      label: '꾸미기',
                                      color: context.palette.pinkSoft,
                                      icon: Icon(
                                        Icons.checkroom,
                                        size: 28,
                                        color: context.palette.ink,
                                      ),
                                      onTap: () =>
                                          setState(() => _decorating = true),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 꾸미기 패널은 방 위에 겹쳐 띄운다 (바닥 영역 크기가 그대로여야
                  // 끌어 놓은 소품 위치(바닥 크기 비율)가 완료 뒤에도 같은 자리에 보인다).
                  // 소품을 고르면 패널 대신 치우기·완료 줄만 보이고, 완료하면 패널로 돌아온다.
                  if (_decorating)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: _movingPropId == null
                          ? DecoratePanel(
                              onDone: () {
                                setState(() => _decorating = false);
                                // 방 꾸미기 미션 (PRD 3.24)
                                ref.read(rewardCheckProvider.notifier).check();
                              },
                              onSelectProp: (id) =>
                                  setState(() => _movingPropId = id),
                            )
                          : _MovePropBar(
                              onRemove: () => _removeMovingProp(),
                              onDone: () =>
                                  setState(() => _movingPropId = null),
                            ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 방 위의 상태 카드와 펫. 펫은 바닥(영역 아래쪽 약 60%)을 돌아다닌다.
  /// 옮기던 소품을 방에서 치우고 꾸미기 패널로 돌아간다.
  Future<void> _removeMovingProp() async {
    final id = _movingPropId;
    if (id == null) return;
    await runItemAction(context, ref, () async {
      await ref.read(itemServiceProvider).removeProp(id);
      return null;
    });
    if (mounted) setState(() => _movingPropId = null);
  }

  /// [tint]는 낮밤 색. 소품·펫에도 방과 같은 색을 덮고, 상태 카드는 덮지 않는다.
  Widget _petStage(PetView view, Color? tint) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      children: [
        Positioned(
          left: 16,
          top: 12,
          child: _StatusCard(
            view: view,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DiaryScreen(pet: view.pet),
              ),
            ),
          ),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: constraints.maxHeight * 0.38,
          bottom: 0,
          child: DayTinted(
            color: tint,
            child: PlacedPropsLayer(
              editing: _decorating,
              selectedId: _movingPropId,
              onSelect: (id) => setState(() => _movingPropId = id),
            ),
          ),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: constraints.maxHeight * 0.38,
          bottom: 0,
          // 꾸미는 동안에는 펫이 패널 위를 걷지 않게 숨긴다(위치·상태는 유지).
          child: _HiddenWhile(
            hidden: _decorating,
            child: DayTinted(
              color: tint,
              child: PetRoamer(
                speciesId: view.pet.speciesId,
                stage: view.pet.stage,
                skinId: view.pet.skinId,
                trailId: view.pet.trailId,
                auraId: view.pet.auraId,
                bubbleId: view.pet.bubbleId,
                bedPropId: view.pet.bedPropId,
                bondLevel: PetRules.bondLevel(view.pet.exp),
                friendshipLevel: PetRules.friendshipLevel(view.pet.exp),
                expression: view.expression,
                personality: Personality.byId(view.pet.personality),
                moodValue: view.stats.moodValue,
                isNight:
                    DayPhaseRules.at(ref.read(nowProvider)()) == DayPhase.night,
                fullSignal: _full,
                feed: _feedShow,
                celebrateSignal: _celebrate,
                inLifeTime:
                    LifeTimeRules.at(ref.read(nowProvider)().hour) ==
                    LifeTimeRules.of(
                      speciesId: view.pet.speciesId,
                      stored: view.pet.lifeTime,
                    ),
                // 본 모션을 도감에 남긴다 (PRD 3.26)
                onMove: (move) => unawaited(
                  ref
                      .read(dexServiceProvider)
                      .recordMove(view.pet.speciesId, move),
                ),
                jumpSignal: _jump,
                emote: _emote,
                emoteSignal: _emoteSignal,
                onTap: () => _tap(view),
                // 놓은 소품에 가끔 가서 논다 (PRD 3.15)
                props: [
                  for (final i
                      in ref.watch(ownedItemsProvider).value ??
                          const <OwnedItem>[])
                    if (i.placedX != null && i.placedY != null)
                      (id: i.itemId, pos: Offset(i.placedX!, i.placedY!)),
                ],
                propSize: PlacedPropsLayer.propSize,
                // 펫이 노는 소품도 함께 움직인다 (PRD 3.32)
                onPropPlay: (id) =>
                    ref.read(propPlayProvider.notifier).play(id),
                // 테마 방을 다 꾸몄으면 가끔 기쁨 춤 (PRD 3.30)
                fullThemeRoom: ThemeSetRules.fullRoom(
                  ref.watch(equippedBackgroundProvider).value,
                  {
                    for (final i
                        in ref.watch(ownedItemsProvider).value ??
                            const <OwnedItem>[])
                      if (i.placedX != null) i.itemId,
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// [hidden]이면 보이지 않고 눌리지도 않지만 자리와 상태는 그대로 둔다.
class _HiddenWhile extends StatelessWidget {
  const _HiddenWhile({required this.hidden, required this.child});

  final bool hidden;
  final Widget child;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: !hidden,
    maintainState: true,
    maintainAnimation: true,
    maintainSize: true,
    child: child,
  );
}

/// 맨 위 줄: 앱 이름·포인트·내 펫·통계.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.balance, required this.pointKey});

  final int? balance;

  /// '+NP'가 날아와 닿는 포인트 칩 (PRD 3.22).
  final GlobalKey pointKey;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 10, 16, 12),
    decoration: BoxDecoration(
      color: context.palette.paper,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
    ),
    child: Row(
      spacing: 8,
      children: [
        Icon(Icons.pets, color: context.palette.pink, size: 28),
        Text('투두펫', style: Theme.of(context).textTheme.headlineSmall),
        const Spacer(),
        if (balance != null) PointPillButton(balance!, pillKey: pointKey),
        // 내 펫: 보유 펫 함께하기·이름·좋아하는 것·일기
        IconButton(
          tooltip: '내 펫',
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.pets_outlined, color: context.palette.ink),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const MyPetsScreen())),
        ),
        // 통계 (PRD 3.10: 홈에서 들어간다)
        IconButton(
          tooltip: '통계',
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.bar_chart_rounded, color: context.palette.ink),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const StatsScreen())),
        ),
      ],
    ),
  );
}

/// 출석 스트릭 "연속 N일" (PRD F8)과 발자국 잔액. 상태 카드 이름 줄 오른쪽, 스트릭 0일이면
/// 그 부분만 숨긴다. (맨 위 줄은 좁고, 따로 한 줄을 두면 카드가 길어져서 이름 줄에 둔다)
class _StatusBadges extends ConsumerWidget {
  const _StatusBadges();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(attendanceStreakProvider).value ?? 0;
    final small = Theme.of(context).textTheme.labelLarge;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        if (days > 0) ...[
          const Icon(
            Icons.local_fire_department,
            size: 16,
            color: Color(0xFFF07B3F),
          ),
          Text('$days일', style: small),
          const SizedBox(width: 6),
        ],
        FootprintCount(style: small),
        const SizedBox(width: 6),
      ],
    );
  }
}

/// 이름·단계와 기분·배고픔·애정도 게이지. 누르면 펫 일기장 (PRD 3.13).
class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.view, required this.onTap});

  final PetView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 다음 단계(3단계 뒤에는 친한 친구·단짝)까지의 애정도. 단짝이면 숫자만 (PRD 3.7).
    final next = PetRules.nextAffectionGoal(
      stage: view.pet.stage,
      affection: view.pet.exp,
    );
    // 내 펫 카드와 같은 테두리 (PRD 3.25): 고른 테두리, 없으면 우정 Lv 2부터 금빛.
    final frame = cardFrameById(view.pet.cardFrameId);
    final gold = PetRules.friendshipLevel(view.pet.exp) >= 2;
    final card = Container(
      width: 210,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: context.palette.paper.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: frame != null
              ? Colors.transparent
              : gold
              ? context.palette.coin
              : context.palette.line,
          width: frame != null || gold ? 3 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${view.pet.name} · ${view.pet.stage}단계',
                  style: Theme.of(context).textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const _StatusBadges(),
              Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: context.palette.inkSoft,
                semanticLabel: '일기장',
              ),
            ],
          ),
          StatBar(
            icon: Icons.sentiment_satisfied_alt,
            label: '기분',
            value: view.mood,
            color: context.palette.mood,
          ),
          StatBar(
            icon: Icons.restaurant,
            label: '배고픔',
            value: view.hunger,
            color: context.palette.hunger,
          ),
          StatBar(
            icon: Icons.favorite,
            label: '애정도',
            value: view.affection,
            // 마지막 단계는 게이지를 가득 채운다.
            max: next ?? math.max(view.affection, 1),
            color: context.palette.affection,
            caption: next == null
                ? '${view.affection}'
                : '${view.affection}/$next',
          ),
          const WeeklyGoalBar(),
        ],
      ),
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: frame == null
            ? card
            : CustomPaint(
                foregroundPainter: CardFramePainter(frame.style, radius: 20),
                child: card,
              ),
      ),
    );
  }
}

/// 돌보기·꾸미기 동그라미 버튼. 글씨 없이 그림만, 길게 누르면 이름이 보인다.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
    this.badge,
  });

  final String label;
  final Color color;
  final Widget icon;
  final VoidCallback onTap;

  /// 오른쪽 위 작은 숫자 (돌보기: 가진 먹이 개수). null이면 없음.
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final button = _circle(context);
    final count = badge;
    if (count == null) return button;
    return Badge(
      label: Text('$count'),
      backgroundColor: count > 0
          ? context.palette.pink
          : context.palette.inkSoft,
      textColor: Colors.white,
      offset: const Offset(-2, 0),
      child: button,
    );
  }

  Widget _circle(BuildContext context) => Tooltip(
    message: label,
    child: Material(
      color: color,
      shape: CircleBorder(
        side: BorderSide(color: context.palette.ink, width: 2),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(dimension: 52, child: Center(child: icon)),
      ),
    ),
  );
}

/// 소품을 옮기는 동안 아래에 보이는 줄: 치우기(휴지통)와 완료.
class _MovePropBar extends StatelessWidget {
  const _MovePropBar({required this.onRemove, required this.onDone});

  final VoidCallback onRemove;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      _RoundButton(
        label: '치우기',
        color: context.palette.paper,
        icon: Icon(Icons.delete_outline, size: 28, color: context.palette.ink),
        onTap: onRemove,
      ),
      Expanded(
        child: SizedBox(
          height: 52,
          child: FilledButton(onPressed: onDone, child: const Text('완료')),
        ),
      ),
    ],
  );
}

class _NoPet extends StatelessWidget {
  const _NoPet({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.palette.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.palette.line, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          const Text('🥚', style: TextStyle(fontSize: 72)),
          Text(
            '아직 함께하는 펫이 없어요',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          FilledButton(onPressed: onPick, child: const Text('펫 고르기')),
        ],
      ),
    ),
  );
}

/// 오늘 할일 완료/전체. 누르면 할일 탭으로 간다.
class _TodaySummary extends ConsumerWidget {
  const _TodaySummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todayTodosProvider).value ?? const [];
    final hasAny = ref.watch(hasAnyTodoProvider).value ?? true;
    final done = todos.where((t) => t.isCompleted).length;
    final style = Theme.of(context).textTheme.titleMedium;
    final today = dateKey(ref.read(nowProvider)());

    // 할일을 한 번도 만든 적 없으면 첫 할일 안내를 눈에 띄게 (PRD F6).
    if (!hasAny) {
      return Material(
        color: context.palette.pinkSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: context.palette.pink, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => addTodo(context, ref, today),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
            child: Row(
              spacing: 12,
              children: [
                Image.asset(
                  'assets/items/first_todo.png',
                  width: 44,
                  height: 44,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text('아직 등록한 할 일이 없어요', style: style),
                      Text(
                        '할일을 적고 끝내면 포인트를 받아요',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.palette.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.add_circle, color: context.palette.pink, size: 32),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: context.palette.paper,
      shape: StadiumBorder(
        side: BorderSide(color: context.palette.line, width: 1.5),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        // 오늘 할 일이 없으면 바로 추가, 있으면 할일 탭으로.
        onTap: todos.isEmpty
            ? () => addTodo(context, ref, today)
            : () => ref.read(mainTabProvider.notifier).select(MainTab.todo),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            spacing: 10,
            children: [
              const Icon(Icons.assignment_turned_in_outlined),
              if (todos.isEmpty)
                Text('오늘 할 일이 없어요', style: style)
              else
                Text.rich(
                  TextSpan(
                    style: style,
                    children: [
                      const TextSpan(text: '오늘 할 일  '),
                      TextSpan(
                        text: '$done',
                        style: TextStyle(color: context.palette.pink),
                      ),
                      TextSpan(text: '/${todos.length}'),
                    ],
                  ),
                ),
              const Spacer(),
              Icon(todos.isEmpty ? Icons.add : Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// 할 일을 끝낸 뒤 '+NP'가 포인트 칩으로 날아가는 글자 (PRD 3.22).
class FlyingPoints extends StatefulWidget {
  const FlyingPoints({
    super.key,
    required this.amount,
    required this.from,
    required this.to,
    required this.onDone,
  });

  final int amount;
  final Offset from;
  final Offset to;
  final VoidCallback onDone;

  @override
  State<FlyingPoints> createState() => _FlyingPointsState();
}

class _FlyingPointsState extends State<FlyingPoints>
    with SingleTickerProviderStateMixin {
  late final _ctl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _ctl,
      builder: (context, child) {
        final t = Curves.easeInOutCubic.transform(_ctl.value);
        // 위로 살짝 떠올랐다가 포인트 칩으로
        final lift = math.sin(t * math.pi) * 40;
        final p = Offset.lerp(widget.from, widget.to, t)! - Offset(0, lift);
        final opacity = _ctl.value < 0.85 ? 1.0 : (1 - _ctl.value) / 0.15;
        return Stack(
          children: [
            Positioned(
              left: p.dx - 40,
              top: p.dy - 16,
              width: 80,
              height: 32,
              child: Opacity(opacity: opacity.clamp(0, 1), child: child),
            ),
          ],
        );
      },
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: context.palette.coin,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '+${widget.amount}P',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: context.palette.ink),
          ),
        ),
      ),
    ),
  );
}
