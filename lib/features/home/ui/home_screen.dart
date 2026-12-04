import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/main_tab.dart';
import '../../../core/ui/point_pill.dart';
import '../../../core/text/josa.dart';
import '../../pet/data/pet_service.dart';
import '../../pet/domain/pet_rules.dart';
import '../../pet/domain/foods.dart';
import '../../pet/domain/pet_expression_rules.dart';
import '../../pet/ui/diary_screen.dart';
import '../../pet/ui/feed_sheet.dart';
import '../../pet/ui/pet_actions.dart';
import '../../pet/ui/pet_picker_sheet.dart';
import '../../pet/ui/pet_providers.dart';
import '../../pet/ui/pet_roamer.dart';
import '../../pet/ui/pet_sprite.dart';
import '../../shop/domain/shop_items.dart';
import '../../shop/ui/shop_providers.dart';
import '../../todo/ui/todo_providers.dart';
import '../../todo/ui/todo_screen.dart' show addTodo;
import '../../stats/ui/stats_screen.dart';
import 'decor_layer.dart';
import 'room_background.dart';

/// 홈 (PRD 7장): 화면을 채우는 넓은 방 위에 돌아다니는 활성 펫(감정 아이콘), 상태 카드,
/// 돌보기·꾸미기, 오늘 할일 요약.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _ticker;
  Timer? _idleTimer;
  final _random = math.Random();
  int _jump = 0;
  bool _decorating = false;
  Emote? _emote;
  int _emoteSignal = 0;

  /// 마지막으로 쓰다듬거나 먹이를 준 시각. 그 뒤 잠깐은 가만히 있을 때 아이콘을 띄우지 않는다
  /// (반응 아이콘 바로 뒤에 엉뚱한 아이콘이 끼어들지 않게).
  DateTime _lastInteraction = DateTime.fromMillisecondsSinceEpoch(0);
  static const _idleQuietAfterInteraction = Duration(seconds: 15);

  bool _checkingRoom = false;

  @override
  void initState() {
    super.initState();
    // 함께하는 펫이 지금 방을 좋아하는데 아직 몰랐으면 홈에서 알려준다 (PRD 3.12).
    // 온보딩 직후·업데이트로 취향이 생긴 펫·펫 교체 뒤 모두 여기서 한 번에 처리한다.
    ref.listenManual(activePetProvider, (_, next) {
      final view = next.value;
      if (view != null && !view.pet.favoriteBackgroundKnown) {
        _announceFavoriteRoom();
      }
    }, fireImmediately: true);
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
    final balance = ref.read(balanceProvider).value ?? 0;
    final food = await showFeedSheet(
      context,
      balance: balance,
      full: !PetRules.canFeed(pet.stats),
      stage: pet.pet.stage,
    );
    if (food == null || !mounted) return;
    final result = await feedPet(context, ref, food);
    if (result == null || !mounted) return;
    _lastInteraction = DateTime.now();
    setState(() => _jump++);
    _showEmote(
      result.grewUp
          ? EmoteTrigger.grewUp
          : result.favorite
          ? EmoteTrigger.fedFavorite
          : EmoteTrigger.fed,
      stage: result.view.pet.stage,
    );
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

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(activePetProvider);
    final balance = ref.watch(balanceProvider).value;
    final background =
        ref.watch(equippedBackgroundProvider).value ?? defaultBackgroundId;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(balance: balance),
            // 방은 맨 위 줄 아래부터 그린다. 화면 폭에 맞춰 그려서 좌우가 잘리지 않고,
            // 창문이 맨 위 줄에 가리지 않는다 (room_background.dart).
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RoomBackground(backgroundId: background),
                  ),
                  // 꾸미기 패널은 방 위에 겹쳐 띄운다. 바닥 영역 크기가 그대로여야
                  // 끌어 놓은 소품 위치(바닥 크기 비율)가 완료 뒤에도 같은 자리에 보인다.
                  // 소품은 패널보다 위에 그려 패널에 가려져도 끌어 옮길 수 있다.
                  if (_decorating)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: DecoratePanel(
                        onDone: () => setState(() => _decorating = false),
                      ),
                    ),
                  Column(
                    children: [
                      Expanded(
                        child: pet.when(
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (e, _) =>
                              Center(child: Text('펫을 불러오지 못했어요: $e')),
                          data: (view) => view == null
                              ? _NoPet(onPick: _pickPet)
                              : _petStage(view),
                        ),
                      ),
                      // 꾸미는 동안에도 자리는 차지해서 바닥 영역 크기를 유지한다.
                      if (pet.value != null)
                        _HiddenWhile(
                          hidden: _decorating,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Row(
                              spacing: 12,
                              children: [
                                Expanded(
                                  child: _BigButton(
                                    label: '돌보기',
                                    color: context.palette.butter,
                                    icon: FoodIcon(
                                      foods.first,
                                      stage: pet.value!.pet.stage,
                                      size: 36,
                                    ),
                                    onTap: () => _feed(pet.value!),
                                  ),
                                ),
                                Expanded(
                                  child: _BigButton(
                                    label: '꾸미기',
                                    color: context.palette.pinkSoft,
                                    icon: Icon(
                                      Icons.checkroom,
                                      size: 32,
                                      color: context.palette.ink,
                                    ),
                                    onTap: () =>
                                        setState(() => _decorating = true),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      _HiddenWhile(
                        hidden: _decorating,
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: _TodaySummary(),
                        ),
                      ),
                    ],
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
  Widget _petStage(PetView view) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      children: [
        Positioned(
          left: 16,
          top: 12,
          child: _StatusCard(
            view: view,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DiaryScreen()),
            ),
          ),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: constraints.maxHeight * 0.38,
          bottom: 0,
          child: PlacedPropsLayer(editing: _decorating),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: constraints.maxHeight * 0.38,
          bottom: 0,
          // 꾸미는 동안에는 펫이 패널 위를 걷지 않게 숨긴다(위치·상태는 유지).
          child: _HiddenWhile(
            hidden: _decorating,
            child: PetRoamer(
              speciesId: view.pet.speciesId,
              stage: view.pet.stage,
              expression: view.expression,
              jumpSignal: _jump,
              emote: _emote,
              emoteSignal: _emoteSignal,
              onTap: () => _tap(view),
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

/// 맨 위 줄: 앱 이름과 포인트.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.balance});

  final int? balance;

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
        const _AttendancePill(),
        if (balance != null) PointPill(balance!),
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

/// 출석 스트릭 "연속 N일" (PRD F8). 0일이면 숨긴다.
class _AttendancePill extends ConsumerWidget {
  const _AttendancePill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(attendanceStreakProvider).value ?? 0;
    if (days == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.palette.pinkSoft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: context.palette.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          const Icon(
            Icons.local_fire_department,
            size: 20,
            color: Color(0xFFF07B3F),
          ),
          Text('연속 $days일', style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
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
    // 다음 단계까지의 애정도. 마지막 단계면 숫자만 (PRD 3.7).
    final next = PetRules.nextStageAffection(view.pet.stage);
    final card = Container(
      width: 210,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: context.palette.paper.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.palette.line, width: 1.5),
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
              Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: context.palette.inkSoft,
                semanticLabel: '일기장',
              ),
            ],
          ),
          _StatBar(
            icon: Icons.sentiment_satisfied_alt,
            label: '기분',
            value: view.mood,
            color: context.palette.mood,
          ),
          _StatBar(
            icon: Icons.restaurant,
            label: '배고픔',
            value: view.hunger,
            color: context.palette.hunger,
          ),
          _StatBar(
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
        ],
      ),
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: card,
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.max = 100,
    this.caption,
  });

  final IconData icon;
  final String label;
  final int value;
  final int max;
  final Color color;

  /// 막대 오른쪽 숫자. 없으면 막대만.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.labelLarge;
    return Row(
      spacing: 6,
      children: [
        Icon(icon, size: 18, color: context.palette.ink),
        SizedBox(width: 42, child: Text(label, style: small)),
        Expanded(
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: context.palette.cream,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: context.palette.line, width: 1.5),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (value / max).clamp(0, 1).toDouble(),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ),
        if (caption != null) Text(caption!, style: small),
      ],
    );
  }
}

/// 돌보기·꾸미기 같은 큰 알약 버튼.
class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: StadiumBorder(
      side: BorderSide(color: context.palette.ink, width: 2),
    ),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: SizedBox(
        height: 64,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            icon,
            Text(label, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    ),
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
  const _TodaySummary();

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
