import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/hisbah_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../auth/application/session_controller.dart';
import '../more/presentation/more_widgets.dart' show pushScreen;
import '../sale/presentation/sale_widgets.dart' show LineCard;
import 'coach_tour.dart';

/// Opens the guide's chapter list from «المزيد», the Home card or the end of a chapter.
void openUsageGuide(BuildContext context) => pushScreen<void>(context, const GuideHubScreen());

/// «دليل الاستخدام»: one short chapter per part of the app. Picking one closes this screen and the
/// chapter runs over the real screens (coach_tour); finished chapters keep a check.
class GuideHubScreen extends ConsumerWidget {
  const GuideHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final tour = ref.read(guideTourProvider.notifier);
    final chapters = tour.chapters();
    final done = ref.watch(guideChaptersDoneProvider).value ?? const <GuideChapter>{};
    final user = session is SignedIn ? session.user : null;

    return Scaffold(
      appBar: AppBar(title: Text(t.guideTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          Text(t.guideHubIntro, style: const TextStyle(fontSize: 16, height: 1.6, color: HisbahColors.inkMuted)),
          const SizedBox(height: 16),
          LineCard(
            child: Column(
              children: [
                for (var i = 0; i < chapters.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: HisbahColors.border),
                  _ChapterTile(
                    chapter: chapters[i],
                    steps: user == null ? 0 : chapters[i].stepsFor(user).length,
                    done: done.contains(chapters[i]),
                    onTap: () {
                      Navigator.of(context).pop();
                      // Once this screen is gone, so the first step finds the bottom bar.
                      WidgetsBinding.instance.addPostFrameCallback((_) => tour.start(chapters[i]));
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({required this.chapter, required this.steps, required this.done, required this.onTap});

  final GuideChapter chapter;
  final int steps;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return InkWell(
      key: Key('guide.chapter.${chapter.name}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: done ? HisbahColors.primary : HisbahColors.primaryTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                done ? Icons.check_rounded : chapter.icon,
                color: done ? HisbahColors.onPrimary : HisbahColors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(chapter.title(t), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    chapter.subtitle(t),
                    style: const TextStyle(fontSize: 14, color: HisbahColors.inkMuted, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    done ? t.guideChapterDone : t.guideChapterSteps(steps),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: done ? HisbahColors.primary : HisbahColors.inkSubtle,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkSubtle),
          ],
        ),
      ),
    );
  }
}

/// On Home until the guide is opened or put off: what it offers, «ابدأ» and «لاحقاً». A guest is
/// told the sample shop is theirs to try.
class GuideCard extends ConsumerWidget {
  const GuideCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(guideSeenProvider).value ?? true) return const SizedBox.shrink();
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final guest = session is SignedIn && session.user.isGuest;
    return Container(
      key: const Key('guide.card'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HisbahColors.primaryTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HisbahColors.primaryOutline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.school_outlined, color: HisbahColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  guest ? t.guideCardTitleGuest : t.guideCardTitle,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(guest ? t.guideCardBodyGuest : t.guideCardBody, style: const TextStyle(height: 1.6)),
          const SizedBox(height: 10),
          Row(
            children: [
              // The theme's filled buttons are full width: share the row.
              Expanded(
                child: FilledButton(
                  key: const Key('guide.start'),
                  onPressed: () => openUsageGuide(context),
                  child: Text(t.guideStart),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                key: const Key('guide.later'),
                onPressed: ref.read(guideTourProvider.notifier).finish,
                child: Text(t.guideLater),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
