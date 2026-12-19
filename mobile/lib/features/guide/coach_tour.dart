import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/hisbah_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../auth/application/session_controller.dart';
import '../auth/domain/app_user.dart';
import 'usage_guide.dart' show openUsageGuide;

/// The guide walks through the real app, one short chapter at a time: the screen darkens, one real
/// control stays lit with a pulse and an arrow, and a card says what it does. A «press» step waits
/// for the control itself; the others go on with «التالي». Controls are found by the Key they
/// already carry (nav.pos, products.add, …), so a screen needs nothing extra to be guided.

typedef GuideWords = String Function(AppLocalizations t);

class GuideStep {
  const GuideStep(this.target, this.title, this.body, {this.press = false, this.when});

  /// The control to light; null: a card in the middle of the screen.
  final Key? target;
  final GuideWords title;
  final GuideWords body;

  /// Pressing the lit control moves on (it usually opens the next screen).
  final bool press;

  /// Shown only to these accounts (role, guest).
  final bool Function(AppUser user)? when;
}

bool _manages(AppUser u) => u.canOverride;
bool _ownsRealStore(AppUser u) => u.role == UserRole.owner && !u.isGuest;

enum GuideChapter {
  home(Icons.space_dashboard_outlined),
  sell(Icons.point_of_sale_rounded),
  customers(Icons.group_outlined),
  goods(Icons.local_shipping_outlined),
  stock(Icons.inventory_2_outlined),
  invoices(Icons.receipt_long_outlined),
  settings(Icons.tune_rounded);

  const GuideChapter(this.icon);

  final IconData icon;

  String title(AppLocalizations t) => switch (this) {
    home => t.gHomeTitle,
    sell => t.gSellTitle,
    customers => t.gCustTitle,
    goods => t.gGoodsTitle,
    stock => t.gStockTitle,
    invoices => t.gInvTitle,
    settings => t.gSetTitle,
  };

  String subtitle(AppLocalizations t) => switch (this) {
    home => t.gHomeSub,
    sell => t.gSellSub,
    customers => t.gCustSub,
    goods => t.gGoodsSub,
    stock => t.gStockSub,
    invoices => t.gInvSub,
    settings => t.gSetSub,
  };

  String done(AppLocalizations t) => switch (this) {
    home => t.gHomeDone,
    sell => t.gSellDone,
    customers => t.gCustDone,
    goods => t.gGoodsDone,
    stock => t.gStockDone,
    invoices => t.gInvDone,
    settings => t.gSetDone,
  };

  /// Receiving goods, suppliers and running costs are for owners and managers (as in «المزيد»).
  bool availableTo(AppUser user) => switch (this) {
    goods || settings => user.canOverride,
    _ => true,
  };

  List<GuideStep> stepsFor(AppUser user) => [
    for (final step in _steps)
      if (step.when?.call(user) ?? true) step,
  ];

  List<GuideStep> get _steps => switch (this) {
    home => [
      GuideStep(const Key('nav.home'), (t) => t.gHomeTabT, (t) => t.gHomeTabB, press: true),
      GuideStep(const Key('home.today'), (t) => t.gHomeTodayT, (t) => t.gHomeTodayB),
      GuideStep(const Key('home.netProfit'), (t) => t.gHomeProfitT, (t) => t.gHomeProfitB, when: _manages),
      GuideStep(const Key('home.outstanding'), (t) => t.gHomeDebtT, (t) => t.gHomeDebtB),
      GuideStep(const Key('home.moneyIn'), (t) => t.gHomeMoneyT, (t) => t.gHomeMoneyB, when: _manages),
      GuideStep(const Key('header.alerts'), (t) => t.gHomeBellT, (t) => t.gHomeBellB),
    ],
    sell => [
      GuideStep(const Key('nav.pos'), (t) => t.gSellTabT, (t) => t.gSellTabB, press: true),
      GuideStep(const Key('cart.scan'), (t) => t.gSellScanT, (t) => t.gSellScanB),
      GuideStep(const Key('cart.search'), (t) => t.gSellSearchT, (t) => t.gSellSearchB),
      GuideStep(const Key('cart.checkout'), (t) => t.gSellPayT, (t) => t.gSellPayB),
      GuideStep(null, (t) => t.gSellHoldT, (t) => t.gSellHoldB),
    ],
    customers => [
      GuideStep(const Key('nav.customers'), (t) => t.gCustTabT, (t) => t.gCustTabB, press: true),
      GuideStep(const Key('customers.add'), (t) => t.gCustAddT, (t) => t.gCustAddB),
      GuideStep(const Key('customers.query'), (t) => t.gCustListT, (t) => t.gCustListB),
      GuideStep(null, (t) => t.gCustPayT, (t) => t.gCustPayB),
    ],
    goods => [
      GuideStep(const Key('nav.more'), (t) => t.gGoodsMoreT, (t) => t.gGoodsMoreB, press: true),
      GuideStep(const Key('more.suppliers'), (t) => t.gGoodsSuppliersT, (t) => t.gGoodsSuppliersB),
      GuideStep(const Key('more.purchases'), (t) => t.gGoodsPurchasesT, (t) => t.gGoodsPurchasesB),
      GuideStep(const Key('nav.products'), (t) => t.gGoodsTabT, (t) => t.gGoodsTabB, press: true),
      GuideStep(const Key('products.add'), (t) => t.gGoodsAddT, (t) => t.gGoodsAddB, press: true),
      GuideStep(const Key('goods.scan'), (t) => t.gGoodsScanT, (t) => t.gGoodsScanB),
      GuideStep(const Key('goods.toSupplier'), (t) => t.gGoodsNextT, (t) => t.gGoodsNextB),
    ],
    stock => [
      GuideStep(const Key('nav.products'), (t) => t.gStockTabT, (t) => t.gStockTabB, press: true),
      GuideStep(const Key('products.stockValue'), (t) => t.gStockValueT, (t) => t.gStockValueB, when: _manages),
      GuideStep(const Key('products.query'), (t) => t.gStockListT, (t) => t.gStockListB),
    ],
    invoices => [
      GuideStep(const Key('nav.more'), (t) => t.gInvMoreT, (t) => t.gInvMoreB, press: true),
      GuideStep(const Key('more.returns'), (t) => t.gInvReturnsT, (t) => t.gInvReturnsB),
      GuideStep(const Key('more.sales'), (t) => t.gInvSalesT, (t) => t.gInvSalesB, press: true),
      GuideStep(null, (t) => t.gInvDetailT, (t) => t.gInvDetailB),
    ],
    settings => [
      GuideStep(const Key('nav.more'), (t) => t.gSetMoreT, (t) => t.gSetMoreB, press: true),
      GuideStep(const Key('more.obligations'), (t) => t.gSetObT, (t) => t.gSetObB),
      GuideStep(const Key('more.store'), (t) => t.gSetStoreT, (t) => t.gSetStoreB, when: _ownsRealStore),
      GuideStep(const Key('more.staff'), (t) => t.gSetStaffT, (t) => t.gSetStaffB, when: _ownsRealStore),
      GuideStep(const Key('more.notifications'), (t) => t.gSetNoticeT, (t) => t.gSetNoticeB, when: (u) => !u.isGuest),
      GuideStep(const Key('more.guide'), (t) => t.gSetGuideT, (t) => t.gSetGuideB),
    ],
  };
}

/// A chapter in progress. [index] −1 is the welcome card (after registering), steps.length the
/// «you finished» card.
class GuideRun {
  const GuideRun(this.chapter, this.steps, this.index);

  final GuideChapter chapter;
  final List<GuideStep> steps;
  final int index;

  bool get welcome => index < 0;
  bool get finished => index >= steps.length;
  GuideStep? get step => welcome || finished ? null : steps[index];
}

String guideSeenKey(int userId) => 'guide.done.$userId';
String guideChaptersKey(int userId) => 'guide.chapters.$userId';

/// True once this account opened or dismissed the guide on this phone (the Home card goes away).
final guideSeenProvider = FutureProvider.autoDispose<bool>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session is! SignedIn) return true;
  return await ref.watch(keyValueStoreProvider).read(guideSeenKey(session.user.id)) != null;
});

/// The chapters this account finished on this phone.
final guideChaptersDoneProvider = FutureProvider.autoDispose<Set<GuideChapter>>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session is! SignedIn) return const {};
  final raw = await ref.watch(keyValueStoreProvider).read(guideChaptersKey(session.user.id)) ?? '';
  return {for (final name in raw.split(',')) ...GuideChapter.values.where((c) => c.name == name)};
});

final guideTourProvider = NotifierProvider<GuideTour, GuideRun?>(GuideTour.new);

class GuideTour extends Notifier<GuideRun?> {
  @override
  GuideRun? build() => null;

  AppUser? get _user => switch (ref.read(sessionProvider)) {
    SignedIn(:final user) => user,
    _ => null,
  };

  /// Chapters this account can take, in order.
  List<GuideChapter> chapters() {
    final user = _user;
    return user == null ? const [] : GuideChapter.values.where((c) => c.availableTo(user)).toList();
  }

  /// [welcome]: a «أهلاً بك» card first (right after registering).
  void start(GuideChapter chapter, {bool welcome = false}) {
    final user = _user;
    if (user == null) return;
    state = GuideRun(chapter, chapter.stepsFor(user), welcome ? -1 : 0);
    _markSeen();
  }

  /// After registering: the goods chapter for those who receive goods, selling for the rest.
  void startFirstSteps() {
    final user = _user;
    if (user == null) return;
    start(GuideChapter.goods.availableTo(user) ? GuideChapter.goods : GuideChapter.sell, welcome: true);
  }

  int get position => (state?.index ?? 0) + 1;

  int get length => state?.steps.length ?? 0;

  void next() {
    final run = state;
    if (run == null) return;
    final index = run.index + 1;
    state = GuideRun(run.chapter, run.steps, index);
    if (index >= run.steps.length) _markChapter(run.chapter);
  }

  /// One step back in the chapter (the card's «السابق»); the first step stays where it is.
  void back() {
    final run = state;
    if (run == null || run.index <= 0) return;
    state = GuideRun(run.chapter, run.steps, run.index - 1);
  }

  /// A tap landed on the lit control of a «press» step.
  void pressed() {
    if (state?.step?.press ?? false) next();
  }

  /// The chapter after [chapter] this account can take, if any.
  GuideChapter? after(GuideChapter chapter) {
    final list = chapters();
    final i = list.indexOf(chapter);
    return i < 0 || i + 1 >= list.length ? null : list[i + 1];
  }

  /// Ends the guide; skipping counts as seen (the Home card does not come back).
  Future<void> finish() async {
    state = null;
    await _markSeen();
  }

  Future<void> _markSeen() async {
    final user = _user;
    if (user == null) return;
    final store = ref.read(keyValueStoreProvider);
    if (await store.read(guideSeenKey(user.id)) != null) return;
    await store.write(guideSeenKey(user.id), DateTime.now().toIso8601String());
    ref.invalidate(guideSeenProvider);
  }

  Future<void> _markChapter(GuideChapter chapter) async {
    final user = _user;
    if (user == null) return;
    final store = ref.read(keyValueStoreProvider);
    final done = (await store.read(guideChaptersKey(user.id)) ?? '').split(',').where((s) => s.isNotEmpty).toSet()
      ..add(chapter.name);
    await store.write(guideChaptersKey(user.id), done.join(','));
    ref.invalidate(guideChaptersDoneProvider);
  }
}

/// The widget carrying [key] that the person can see now: on the top route, not in a hidden tab.
Element? _findTarget(Key key) {
  Element? found;
  void visit(Element element) {
    if (found != null) return;
    if (element.widget.key == key && _visible(element)) {
      found = element;
      return;
    }
    element.visitChildElements(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildElements(visit);
  return found;
}

bool _visible(Element element) {
  if (!(ModalRoute.of(element)?.isCurrent ?? true)) return false;
  var shown = true;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if ((widget is Offstage && widget.offstage) ||
        (widget is TickerMode && !widget.enabled) ||
        (widget is Visibility && !widget.visible)) {
      shown = false;
    }
    return shown;
  });
  final box = element.renderObject;
  return shown && box is RenderBox && box.attached && box.hasSize && box.size.longestSide > 0;
}

Rect? _rectOf(Element? element) {
  if (element == null || !element.mounted) return null;
  final box = element.renderObject;
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// The page's own vertical list on the top route, to scroll a control that is not built yet into view.
ScrollableState? _mainScrollable() {
  ScrollableState? found;
  void visit(Element element) {
    if (found != null) return;
    if (element is StatefulElement && element.state is ScrollableState) {
      final state = element.state as ScrollableState;
      if (state.position.axis == Axis.vertical &&
          state.position.hasContentDimensions &&
          state.position.maxScrollExtent > 0 &&
          _visible(element)) {
        found = state;
        return;
      }
    }
    element.visitChildElements(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildElements(visit);
  return found;
}

/// Above every route, so the guide follows the person from screen to screen.
class CoachOverlay extends ConsumerStatefulWidget {
  const CoachOverlay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CoachOverlay> createState() => _CoachOverlayState();
}

class _CoachOverlayState extends ConsumerState<CoachOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  Element? _target;
  Rect? _rect;
  GuideRun? _run;
  DateTime _stepSince = DateTime.now();
  DateTime _lastSearch = DateTime(0);
  int _seeks = 0;
  bool _scrolled = false;

  /// Not on screen for a while: the step is told in a card instead.
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    _pulse.addListener(_follow);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  /// A new step: forget the last control and look again.
  void _reset(GuideRun? run) {
    _run = run;
    _target = null;
    _rect = null;
    _stepSince = DateTime.now();
    _lastSearch = DateTime(0);
    _seeks = 0;
    _scrolled = false;
    _missing = false;
  }

  /// Every frame of the pulse: where the control is now (it moves with a scroll, a keyboard or a
  /// page sliding in). The tree is searched again a few times a second, not every frame.
  void _follow() {
    final key = _run?.step?.target;
    if (key == null) return;
    final now = DateTime.now();
    if (_target == null || !_target!.mounted || now.difference(_lastSearch) > const Duration(milliseconds: 300)) {
      _lastSearch = now;
      _target = _findTarget(key);
      if (_target == null) _seek(now);
    }
    final target = _target;
    if (target != null && !_scrolled && !(_run!.step!.press)) {
      _scrolled = true;
      // An info step points at something further down the page: bring it up.
      final rect = _rectOf(target);
      final height = MediaQuery.sizeOf(context).height;
      if (rect != null && (rect.top < 80 || rect.bottom > height - 120)) {
        Scrollable.ensureVisible(target, alignment: .3, duration: const Duration(milliseconds: 300));
      }
    }
    final rect = _rectOf(target);
    final missing = rect == null && now.difference(_stepSince) > const Duration(milliseconds: 2200);
    if (rect != _rect || missing != _missing) {
      setState(() {
        _rect = rect;
        _missing = missing;
      });
    }
  }

  /// The control may sit below the fold of a long list and not be built yet: scroll down a little.
  void _seek(DateTime now) {
    if (_seeks >= 6 || now.difference(_stepSince) < const Duration(milliseconds: 450)) return;
    final list = _mainScrollable();
    if (list == null) {
      _seeks = 6;
      return;
    }
    final position = list.position;
    if (position.pixels >= position.maxScrollExtent) {
      _seeks = 6;
      return;
    }
    _seeks++;
    position.animateTo(
      (position.pixels + position.viewportDimension * .7).clamp(0, position.maxScrollExtent),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _onPointerUp(PointerUpEvent event) {
    final rect = _rect;
    final run = ref.read(guideTourProvider);
    if (rect == null || run?.step?.press != true) return;
    if (rect.inflate(6).contains(event.position)) {
      // After the control has had its tap.
      Future.microtask(ref.read(guideTourProvider.notifier).pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final run = ref.watch(guideTourProvider);
    if (!identical(run, _run)) {
      _reset(run);
      // Look for the new step's control as soon as this frame is laid out, not a pulse later.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _follow();
      });
    }
    if (run == null) {
      if (_pulse.isAnimating) _pulse.stop();
      return widget.child;
    }
    final step = run.step;
    final card = step == null || step.target == null || (_rect == null && _missing);
    if (step?.target == null) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
    final rect = _rect;

    return Listener(
      onPointerUp: _onPointerUp,
      child: Stack(
        textDirection: Directionality.of(context),
        children: [
          widget.child,
          if (card)
            Positioned.fill(child: _CenterCard(run: run))
          else if (rect != null)
            ..._spotlight(run, step, rect),
        ],
      ),
    );
  }

  List<Widget> _spotlight(GuideRun run, GuideStep step, Rect target) {
    final size = MediaQuery.sizeOf(context);
    final hole = target.inflate(6);
    final below = hole.center.dy < size.height / 2;

    return [
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (_, _) => CustomPaint(painter: _ScrimPainter(hole, _pulse.value)),
          ),
        ),
      ),
      // Everything around the lit control takes the touch; on a «press» step the control gets it,
      // otherwise «التالي» moves on (so a tap on the card under it does not leave the screen).
      _Blocker(Rect.fromLTRB(0, 0, size.width, hole.top)),
      _Blocker(Rect.fromLTRB(0, hole.bottom, size.width, size.height)),
      _Blocker(Rect.fromLTRB(0, hole.top, hole.left, hole.bottom)),
      _Blocker(Rect.fromLTRB(hole.right, hole.top, size.width, hole.bottom)),
      if (!step.press) _Blocker(hole),
      Positioned(
        left: (hole.center.dx - 16).clamp(8, size.width - 40),
        top: below ? hole.bottom + 8 : null,
        bottom: below ? null : size.height - hole.top + 8,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (_, child) {
            final wave = (_pulse.value < .5 ? _pulse.value : 1 - _pulse.value) * 16;
            return Transform.translate(offset: Offset(0, below ? wave : -wave), child: child);
          },
          child: Icon(
            below ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 32,
            color: HisbahColors.onPrimary,
          ),
        ),
      ),
      Positioned(
        left: 16,
        right: 16,
        top: below ? hole.bottom + 56 : null,
        bottom: below ? null : size.height - hole.top + 56,
        child: _StepCard(run: run, step: step),
      ),
    ];
  }
}

class _Blocker extends StatelessWidget {
  const _Blocker(this.rect);

  final Rect rect;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: rect,
    child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {}),
  );
}

class _ScrimPainter extends CustomPainter {
  _ScrimPainter(this.hole, this.progress);

  final Rect hole;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final lit = RRect.fromRectAndRadius(hole, const Radius.circular(HisbahRadius.button));
    final scrim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(lit);
    canvas.drawPath(scrim, Paint()..color = const Color(0xB815233B));
    canvas.drawRRect(
      lit.inflate(progress * 12),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: 1 - progress),
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter old) => old.hole != hole || old.progress != progress;
}

/// Under or over the lit control: the step number (the one copper accent), where we are in the
/// chapter, what the control does, and the way on: «التالي» (unless the control itself is the way
/// on), «السابق» after the first step, and «إنهاء» to leave the guide.
const _cardButtonPadding = EdgeInsets.symmetric(horizontal: 14);
const _cardButtonText = TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 16, fontWeight: FontWeight.w700);

class _StepCard extends ConsumerWidget {
  const _StepCard({required this.run, required this.step});

  final GuideRun run;
  final GuideStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final tour = ref.read(guideTourProvider.notifier);
    return Material(
      key: Key('guide.step.${run.chapter.name}.${run.index}'),
      color: HisbahColors.raised,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HisbahRadius.card),
        side: const BorderSide(color: HisbahColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  key: const Key('guide.number'),
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: HisbahColors.copperTint, shape: BoxShape.circle),
                  child: Text(
                    '${tour.position}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF8E4A22)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${run.chapter.title(t)} · ${t.guideStep(tour.position, tour.length)}',
                    key: const Key('guide.progress'),
                    style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(step.title(t), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: HisbahColors.ink)),
            const SizedBox(height: 2),
            Text(step.body(t), style: const TextStyle(fontSize: 16, color: HisbahColors.inkMuted, height: 1.5)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextButton(
                  key: const Key('guide.skip'),
                  onPressed: tour.finish,
                  style: TextButton.styleFrom(
                    foregroundColor: HisbahColors.inkMuted,
                    minimumSize: const Size(48, 48),
                    padding: _cardButtonPadding,
                    textStyle: _cardButtonText,
                  ),
                  child: Text(t.guideEndShort),
                ),
                // Back and next stay side by side; at large text they stack instead of overflowing.
                Expanded(
                  child: OverflowBar(
                    alignment: MainAxisAlignment.end,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 4,
                    overflowSpacing: 4,
                    children: [
                      if (run.index > 0)
                        TextButton(
                          key: const Key('guide.back'),
                          onPressed: tour.back,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: _cardButtonPadding,
                            textStyle: _cardButtonText,
                          ),
                          child: Text(t.guidePrevious),
                        ),
                      if (!step.press)
                        FilledButton(
                          key: const Key('guide.next'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(96, 48),
                            padding: _cardButtonPadding,
                            textStyle: _cardButtonText,
                          ),
                          onPressed: tour.next,
                          child: Text(t.guideNext),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Cards in the middle of the dark screen: the welcome, a step with nothing to point at (or whose
/// control is not on screen), and the end of a chapter with the way to the next one.
class _CenterCard extends ConsumerWidget {
  const _CenterCard({required this.run});

  final GuideRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final tour = ref.read(guideTourProvider.notifier);
    final step = run.step;
    final next = run.finished ? tour.after(run.chapter) : null;

    final (String key, String? over, String title, String body) = run.welcome
        ? ('welcome', null, t.guideWelcomeTitle, t.guideWelcomeBodyNew)
        : run.finished
        ? (
            'done',
            null,
            t.guideChapterDoneTitle(run.chapter.title(t)),
            next == null ? '${run.chapter.done(t)}\n${t.guideAllDone}' : run.chapter.done(t),
          )
        : (
            '${run.chapter.name}.${run.index}',
            '${run.chapter.title(t)} · ${t.guideStep(tour.position, tour.length)}',
            step!.title(t),
            step.target == null ? step.body(t) : '${step.body(t)}\n${t.guideNotHere}',
          );

    final List<Widget> actions = run.welcome
        ? [
            FilledButton(key: const Key('guide.next'), onPressed: tour.next, child: Text(t.guideStart)),
            TextButton(key: const Key('guide.skip'), onPressed: tour.finish, child: Text(t.coachSkip)),
          ]
        : run.finished
        ? [
            if (next != null)
              FilledButton(
                key: const Key('guide.nextChapter'),
                onPressed: () => tour.start(next),
                child: Text(t.guideNextChapter(next.title(t))),
              )
            else
              FilledButton(key: const Key('guide.finish'), onPressed: tour.finish, child: Text(t.guideFinish)),
            TextButton(
              key: const Key('guide.hub'),
              onPressed: () {
                tour.finish();
                final navigator = Navigator.maybeOf(context, rootNavigator: true);
                if (navigator != null) openUsageGuide(navigator.context);
              },
              child: Text(t.guideBackToHub),
            ),
          ]
        : [
            FilledButton(key: const Key('guide.next'), onPressed: tour.next, child: Text(t.guideNext)),
            TextButton(key: const Key('guide.skip'), onPressed: tour.finish, child: Text(t.guideEnd)),
          ];

    return ColoredBox(
      color: const Color(0xB815233B),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Material(
            key: Key('guide.step.$key'),
            color: HisbahColors.raised,
            borderRadius: BorderRadius.circular(HisbahRadius.card),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (run.finished)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Icon(Icons.check_circle_rounded, size: 44, color: HisbahColors.primary),
                    ),
                  if (over != null)
                    Text(
                      over,
                      key: const Key('guide.progress'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted),
                    ),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.6)),
                  const SizedBox(height: 16),
                  ...actions,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
