import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/motion/motion.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../guide/coach_tour.dart';
import '../application/assistant_controller.dart';
import 'assistant_screen.dart' show openAssistant;
import 'haseeb_mascot.dart';

/// «حسيب» floating over the tabs, one tap from the assistant on every screen of the shell.
///
/// Calm by default: he idles in a corner. After [boredAfter] with no touch on the screen he gets
/// bored and offers help once in a small bubble («تحتاج مساعدة في هذه الخطوة؟»). Any touch puts the
/// bubble away and starts the wait again; its ✕ keeps it away for the rest of the visit. He can be
/// dragged up or down either edge when he covers something, and stays where he was put.
///
/// He steps aside when he would get in the way: on [hidden] screens (the till), while the
/// keyboard is up, during the guided tour, and whenever the assistant is not available to this shop.
class HaseebDock extends ConsumerStatefulWidget {
  const HaseebDock({super.key, required this.screen, this.hidden = false, required this.child});

  /// Which screen is showing; a new one is a new step, so the wait starts again.
  final Object screen;

  final bool hidden;
  final Widget child;

  static const boredAfter = Duration(seconds: 30);

  /// Tests start each case from a fresh visit (where he sits and the ✕ are kept per visit).
  @visibleForTesting
  static void resetVisit() => _HaseebDockState._resetVisit();

  @override
  ConsumerState<HaseebDock> createState() => _HaseebDockState();
}

class _HaseebDockState extends ConsumerState<HaseebDock> {
  static const _width = 40.0;
  static const _disc = 60.0; // his white disc, so he reads apart from the page under him
  static const _box = Size(64, 64); // the disc plus a touch margin around it
  static const _edge = 8.0;

  // Where he was left, kept for the whole visit (across tabs and rebuilds of the shell).
  static bool? _onLeft;
  static double _gap = 12;

  // The ✕ on the bubble: no more offers until the app is opened again.
  static bool _muted = false;

  static void _resetVisit() {
    _onLeft = null;
    _gap = 12;
    _muted = false;
  }

  Timer? _timer;
  bool _bored = false;
  bool _opening = false;
  Offset? _drag;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(HaseebDock old) {
    super.didUpdateWidget(old);
    if (old.screen != widget.screen) _poke();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _arm() {
    _timer?.cancel();
    _timer = Timer(HaseebDock.boredAfter, () {
      if (mounted) setState(() => _bored = true);
    });
  }

  /// A touch anywhere: he is not bored any more, and the half minute starts again.
  void _poke() {
    if (_bored && mounted) setState(() => _bored = false);
    _arm();
  }

  Future<void> _open() async {
    Haptics.tap();
    setState(() {
      _opening = true;
      _bored = false;
    });
    await openAssistant(context);
    if (!mounted) return;
    setState(() => _opening = false);
    _arm();
  }

  void _mute() {
    _muted = true;
    _poke();
  }

  bool _available() {
    final session = ref.watch(sessionProvider);
    if (session is! SignedIn || session.user.notebookOnly) return false;
    if (ref.watch(guideTourProvider) != null) return false;
    return ref.watch(assistantStatusProvider).value?.enabled ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = View.of(context).viewInsets.bottom > 0;
    final shows = !widget.hidden && !keyboard && _available();
    final busy = ref.watch(assistantControllerProvider.select((s) => s.busy));
    final mood = _opening
        ? HaseebMood.talking
        : busy
        ? HaseebMood.thinking
        : _bored
        ? HaseebMood.bored
        : HaseebMood.idle;
    final offer = shows && _bored && !_muted && !_opening;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _poke(),
      // The screen itself sits outside the measuring, so only his own layer is laid out again.
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          if (shows)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, box) {
                  final pad = MediaQuery.paddingOf(context);
                  final rtl = Directionality.of(context) == TextDirection.rtl;
                  // The usual corner for a floating button: the end side, so in Arabic the left.
                  final onLeft = _onLeft ?? rtl;
                  final minTop = pad.top + _edge;
                  final maxTop = box.maxHeight - pad.bottom - _box.height - _edge;
                  final rest = Offset(
                    onLeft ? _edge : box.maxWidth - _box.width - _edge,
                    (box.maxHeight - pad.bottom - _gap - _box.height).clamp(minTop, maxTop),
                  );
                  final at = _drag ?? rest;
                  final settle = _drag != null ? Duration.zero : HisbahMotion.of(context, HisbahMotion.base);
                  // The bubble opens above him, or below when he was dragged near the top.
                  final below = at.dy - pad.top < 120;

                  return Stack(
                    children: [
                      AnimatedPositioned(
                        key: const Key('haseeb.dock'),
                        duration: settle,
                        curve: Curves.easeOutCubic,
                        left: at.dx,
                        top: at.dy,
                        width: _box.width,
                        height: _box.height,
                        child: Semantics(
                          button: true,
                          label: AppLocalizations.of(context).haseebDockOpen,
                          excludeSemantics: true,
                          child: GestureDetector(
                            key: const Key('haseeb.open'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _open,
                            onPanStart: (_) => setState(() => _drag = at),
                            onPanUpdate: (d) => setState(() {
                              final next = (_drag ?? at) + d.delta;
                              _drag = Offset(
                                next.dx.clamp(_edge, box.maxWidth - _box.width - _edge),
                                next.dy.clamp(minTop, maxTop),
                              );
                            }),
                            onPanEnd: (_) => setState(() {
                              final end = _drag ?? at;
                              _onLeft = end.dx + _box.width / 2 < box.maxWidth / 2;
                              _gap = box.maxHeight - pad.bottom - _box.height - end.dy;
                              _drag = null;
                            }),
                            child: Center(
                              child: Container(
                                width: _disc,
                                height: _disc,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: HisbahColors.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: HisbahColors.border),
                                  boxShadow: const [
                                    BoxShadow(color: HisbahColors.shadow, blurRadius: 14, offset: Offset(0, 4)),
                                  ],
                                ),
                                child: HaseebMascot(mood: mood, size: _width),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (offer && _drag == null)
                        Positioned(
                          left: onLeft ? _edge : null,
                          right: onLeft ? null : _edge,
                          top: below ? at.dy + _box.height + 4 : null,
                          bottom: below ? null : box.maxHeight - at.dy + 2,
                          child: _Offer(onOpen: _open, onClose: _mute),
                        ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// «تحتاج مساعدة في هذه الخطوة؟»: a quiet card by his side, with a copper mark as the one accent.
class _Offer extends StatelessWidget {
  const _Offer({required this.onOpen, required this.onClose});

  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final duration = HisbahMotion.of(context, HisbahMotion.base);
    // It comes in softly (or at once with animations off) and leaves at the next touch.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.scale(scale: 0.92 + 0.08 * v, child: child),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: HisbahColors.shadow, blurRadius: 18, offset: Offset(0, 6))],
          ),
          child: Material(
            key: const Key('haseeb.offer'),
            color: HisbahColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: HisbahColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              liveRegion: true,
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14, top: 4, bottom: 4, end: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        // Copper after the Ivory palette (#95) lands here; the warning tone until then.
                        decoration: BoxDecoration(color: StatusTone.warning.fg, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          t.haseebDockHelp,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: HisbahColors.ink,
                            height: 1.3,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('haseeb.offer.close'),
                        onPressed: onClose,
                        tooltip: t.haseebDockHide,
                        icon: const Icon(Icons.close_rounded, size: 20, color: HisbahColors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
