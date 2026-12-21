import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/config/store_rules.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/message_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../sale/presentation/sale_widgets.dart' show ToneCard;
import '../domain/app_user.dart';
import 'subscription_expired_screen.dart' show externalLinkLauncherProvider;

final _summaryProvider = FutureProvider.autoDispose<SubscriptionSummary>(
  (ref) => ref.watch(authRepositoryProvider).subscription(),
);

/// After the trial, with the free debt notebook open (owner's decision, 2026-12-14): what the home,
/// till and products tabs show instead of their screens. It says the notebook is free and opens it;
/// the rest of the shop is simply «not active for your store».
///
/// Google Play payments policy: no price, plan, payment or renewal wording or link here. The only
/// contact is the neutral «تواصل مع الدعم» WhatsApp button, as on the renewal screen.
///
/// App Store (Guideline 3.1.1, [StoreRules.appleReviewSafe]): no support button and no trial or
/// subscription wording; the notebook still opens exactly as on Android.
class NotebookLockedView extends ConsumerStatefulWidget {
  const NotebookLockedView({super.key, required this.user});

  final AppUser user;

  @override
  ConsumerState<NotebookLockedView> createState() => _NotebookLockedViewState();
}

class _NotebookLockedViewState extends ConsumerState<NotebookLockedView> {
  bool _checking = false;
  bool _stillInactive = false;
  bool _supportFailed = false;
  ApiFailure? _failure;

  Future<void> _check() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _failure = null;
      _stillInactive = false;
    });
    try {
      final summary = await ref.read(sessionProvider.notifier).recheckSubscription();
      if (mounted) setState(() => _stillInactive = !summary.hasAccess);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _contactSupport(String number) async {
    final user = widget.user;
    final text = AppLocalizations.of(context).subscriptionSupportMessage(user.storeName, user.phone ?? '');
    var opened = false;
    try {
      opened = await ref.read(externalLinkLauncherProvider)(
        Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent(text)}'),
      );
    } on Object {
      opened = false;
    }
    if (mounted) setState(() => _supportFailed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final paid = widget.user.subscriptionState == 'expired';
    final apple = StoreRules.appleReviewSafe;
    final support = apple ? null : ref.watch(_summaryProvider).value?.supportWhatsapp;

    return Column(
      key: const Key('notebook.locked'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          apple
              ? t.iosStoreInactiveTitle
              : paid
              ? t.subscriptionPaidEndedTitle
              : t.subscriptionTrialEndedTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 14),
        ToneCard(
          tone: StatusTone.paid,
          icon: Icons.menu_book_rounded,
          title: t.notebookTitle,
          children: [
            Text(t.notebookBody, style: const TextStyle(fontSize: 14, height: 1.6)),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          key: const Key('notebook.open'),
          onPressed: () => GoRouter.of(context).go('/customers'),
          icon: const Icon(Icons.group_rounded),
          label: Text(t.notebookOpen),
        ),
        const SizedBox(height: 18),
        MessageBanner(
          icon: Icons.verified_user_outlined,
          tone: StatusTone.paid,
          text: apple ? t.iosDataSafe : t.subscriptionDataSafe,
        ),
        if (_failure != null) ...[
          const SizedBox(height: 12),
          MessageBanner(
            icon: Icons.warning_amber_rounded,
            text: _failure is NetworkFailure ? t.networkError : t.serverError,
          ),
        ],
        if (_stillInactive) ...[
          const SizedBox(height: 12),
          MessageBanner(
            icon: Icons.schedule,
            tone: StatusTone.pending,
            text: apple ? t.iosStillInactive : t.subscriptionStillInactive,
          ),
        ],
        const SizedBox(height: 12),
        Text(apple ? t.iosHowTo : t.subscriptionHowTo, style: const TextStyle(fontSize: 14, height: 1.6, color: HisbahColors.inkMuted)),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const Key('notebook.checkAgain'),
          onPressed: _checking ? null : _check,
          child: Text(_checking ? t.subscriptionChecking : t.subscriptionCheckAgain),
        ),
        if (support != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            key: const Key('notebook.support'),
            onPressed: () => _contactSupport(support),
            icon: const Icon(Icons.support_agent_outlined),
            label: Text(t.subscriptionContactSupport),
          ),
          if (_supportFailed)
            MessageBanner(
              icon: Icons.warning_amber_rounded,
              text: t.subscriptionWhatsappFailed(support.startsWith('970') ? '0${support.substring(3)}' : support),
            ),
        ],
      ],
    );
  }
}
