import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/motion/motion.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/hisbah_logo.dart';
import '../../../l10n/app_localizations.dart';

/// Set once the welcome steps were finished or skipped on this phone (not per account).
const welcomeSeenKey = 'welcome.seen';

/// False on a phone that never saw the welcome steps: the sign-in screen shows them first.
final welcomeSeenProvider = FutureProvider<bool>((ref) async {
  return await ref.watch(keyValueStoreProvider).read(welcomeSeenKey) != null;
});

/// Four short steps before the first sign-in: what Hisbah does for a shop, one idea per step.
/// «تخطي» and the last step's «ابدأ» both lead to sign-in and are never shown again on this phone.
class WelcomeFlow extends ConsumerStatefulWidget {
  const WelcomeFlow({super.key});

  @override
  ConsumerState<WelcomeFlow> createState() => _WelcomeFlowState();
}

class _WelcomeFlowState extends ConsumerState<WelcomeFlow> {
  final _pages = PageController();
  int _index = 0;
  bool _leaving = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<_Step> _steps(AppLocalizations t) => [
    _Step(Icons.qr_code_scanner_rounded, t.welcome1Title, t.welcome1Body),
    _Step(Icons.menu_book_rounded, t.welcome2Title, t.welcome2Body),
    _Step(Icons.inventory_2_outlined, t.welcome3Title, t.welcome3Body),
    _Step(Icons.cloud_done_outlined, t.welcome4Title, t.welcome4Body),
  ];

  Future<void> _finish() async {
    if (_leaving) return;
    _leaving = true;
    await ref.read(keyValueStoreProvider).write(welcomeSeenKey, '1');
    ref.invalidate(welcomeSeenProvider);
  }

  void _next(int count) {
    if (_index >= count - 1) {
      _finish();
      return;
    }
    Haptics.select();
    final reduced = HisbahMotion.reduced(context);
    if (reduced) {
      _pages.jumpToPage(_index + 1);
    } else {
      _pages.nextPage(duration: HisbahMotion.base + const Duration(milliseconds: 60), curve: HisbahMotion.move);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final steps = _steps(t);
    final last = _index == steps.length - 1;
    final reduced = HisbahMotion.reduced(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        key: const Key('welcome'),
        backgroundColor: HisbahColors.ground,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 0),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      const HisbahLogo(markSize: 28, vertical: false),
                      const Spacer(),
                      // Kept in place on the last step (invisible), so nothing jumps.
                      Visibility(
                        visible: !last,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: TextButton(
                          key: const Key('welcome.skip'),
                          onPressed: _finish,
                          style: TextButton.styleFrom(
                            foregroundColor: HisbahColors.inkMuted,
                            minimumSize: const Size(64, 48),
                            textStyle: const TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          child: Text(t.welcomeSkip),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  key: const Key('welcome.pages'),
                  controller: _pages,
                  itemCount: steps.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => AnimatedBuilder(
                    animation: _pages,
                    builder: (context, child) {
                      if (reduced || !_pages.hasClients || !_pages.position.haveDimensions) return child!;
                      // Calm parallax: the step drifts a little and fades as it leaves.
                      final delta = ((_pages.page ?? _index.toDouble()) - i).clamp(-1.0, 1.0);
                      return Opacity(
                        opacity: (1 - delta.abs() * 0.85).clamp(0.0, 1.0),
                        child: Transform.translate(offset: Offset(delta * 36, 0), child: child),
                      );
                    },
                    child: _StepView(step: steps[i], index: i),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      label: t.welcomeProgress(_index + 1, steps.length),
                      child: ExcludeSemantics(
                        child: Row(
                          key: const Key('welcome.progress'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < steps.length; i++)
                              AnimatedContainer(
                                duration: HisbahMotion.of(context, HisbahMotion.base),
                                curve: HisbahMotion.enter,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: i == _index ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i == _index ? HisbahColors.primary : HisbahColors.progressTrack,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const Key('welcome.next'),
                      onPressed: () => _next(steps.length),
                      child: Text(last ? t.welcomeStart : t.welcomeNext),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step {
  const _Step(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;
}

class _StepView extends StatelessWidget {
  const _StepView({required this.step, required this.index});

  final _Step step;
  final int index;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: Column(
          key: Key('welcome.step.$index'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Emblem(icon: step.icon, size: box.maxHeight < 420 ? 150 : 200),
            const SizedBox(height: 36),
            Text(
              step.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, height: 1.35, fontWeight: FontWeight.w700, color: HisbahColors.ink),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                step.body,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, height: 1.6, color: HisbahColors.inkMuted),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The flat 2D picture of a step: a pale turquoise disc, a white tile with the idea's icon, and the
/// one copper accent of the screen. Built from shapes and the icon font (no image asset: stays OTA).
class _Emblem extends StatelessWidget {
  const _Emblem({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tile = size * 0.52;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.86,
            height: size * 0.86,
            decoration: const BoxDecoration(color: HisbahColors.primaryTint, shape: BoxShape.circle),
          ),
          // A quiet navy rule under the tile: the ledger line of the brand.
          PositionedDirectional(
            bottom: size * 0.2,
            child: Container(
              width: tile * 0.7,
              height: 6,
              decoration: BoxDecoration(color: HisbahColors.navy.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(3)),
            ),
          ),
          Container(
            width: tile,
            height: tile,
            decoration: BoxDecoration(
              color: HisbahColors.surface,
              borderRadius: BorderRadius.circular(tile * 0.26),
              border: Border.all(color: HisbahColors.border),
              boxShadow: const [BoxShadow(color: HisbahColors.shadow, blurRadius: 18, offset: Offset(0, 6))],
            ),
            child: Icon(icon, size: tile * 0.48, color: HisbahColors.primary),
          ),
          PositionedDirectional(
            top: size * 0.14,
            end: size * 0.16,
            child: Container(
              width: size * 0.07,
              height: size * 0.07,
              decoration: const BoxDecoration(color: HisbahColors.copper, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}
