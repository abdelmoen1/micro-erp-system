import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/config/store_rules.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/hisbah_logo.dart';
import '../../../core/widgets/message_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../more/presentation/delete_account_screen.dart';
import '../../more/presentation/more_widgets.dart';
import '../application/session_controller.dart';
import '../domain/app_user.dart';

/// Opens a link outside the app (WhatsApp invitations, the web back office). Overridden in tests.
final externalLinkLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

final _date = DateFormat('dd/MM/yyyy', 'en');

/// The store's trial or paid subscription has ended. The session is kept and the data untouched;
/// the server refuses every business call (403 SUBSCRIPTION_EXPIRED) until the subscription is
/// active again. «تحقق من جديد» returns to the app once it is.
///
/// Google Play payments policy: this screen never offers a way to buy or pay and never links to a
/// payment method. Its only contact is a neutral «تواصل مع الدعم» WhatsApp button (no renewal, price
/// or payment wording in the label or the pre-filled message), shown when the server has a number.
///
/// App Store (Guideline 3.1.1, [StoreRules.appleReviewSafe]): stricter still. No support button, no
/// end date, and neutral texts that never say subscription, trial or renewal: the store's sections are
/// simply not active, the data is safe, and «تحقق من جديد» brings it back once it is.
class SubscriptionExpiredScreen extends ConsumerStatefulWidget {
  const SubscriptionExpiredScreen({super.key});

  @override
  ConsumerState<SubscriptionExpiredScreen> createState() => _SubscriptionExpiredScreenState();
}

class _SubscriptionExpiredScreenState extends ConsumerState<SubscriptionExpiredScreen> {
  SubscriptionSummary? _summary;
  bool _checking = false;
  bool _stillInactive = false;
  bool _supportFailed = false;
  ApiFailure? _failure;

  @override
  void initState() {
    super.initState();
    // The dates come from GET /subscription; also notices a renewal at once.
    Future.microtask(() => _check(userAsked: false));
  }

  Future<void> _check({required bool userAsked}) async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _failure = null;
      _stillInactive = false;
    });
    try {
      final summary = await ref.read(sessionProvider.notifier).recheckSubscription();
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _stillInactive = userAsked && !summary.hasAccess;
      });
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _contactSupport(String number, AppUser? user) async {
    final text = AppLocalizations.of(context).subscriptionSupportMessage(user?.storeName ?? '', user?.phone ?? '');
    var opened = false;
    try {
      opened = await ref.read(externalLinkLauncherProvider)(Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent(text)}'));
    } catch (_) {
      opened = false;
    }
    if (mounted) setState(() => _supportFailed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);
    final lapsed = session is SubscriptionLapsed ? session : null;
    final user = lapsed?.user;
    final summary = _summary;
    final paid = summary?.paidExpired ?? user?.subscriptionState == 'expired';
    final endedOn = paid ? summary?.subscriptionExpiresAt : (summary?.trialEndsAt ?? user?.trialEndsAt);
    final apple = StoreRules.appleReviewSafe;
    final supportNumber = apple ? null : summary?.supportWhatsapp ?? lapsed?.supportWhatsapp;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: HisbahColors.primary,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, viewport) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: HisbahLogo(markSize: 80, color: HisbahColors.surface)),
                    ),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: HisbahColors.surface,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(HisbahRadius.sheet)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(24, 28, 24, 32 + MediaQuery.paddingOf(context).bottom),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Icon(Icons.lock_clock_outlined, size: 44, color: StatusTone.pending.fg),
                            const SizedBox(height: 12),
                            Text(
                              apple
                                  ? t.iosStoreInactiveTitle
                                  : paid
                                  ? t.subscriptionPaidEndedTitle
                                  : t.subscriptionTrialEndedTitle,
                              key: const Key('subscription.title'),
                              style: theme.textTheme.headlineMedium,
                            ),
                            if (user != null && apple)
                              Text(user.storeName, style: const TextStyle(fontSize: 15, color: HisbahColors.inkMuted))
                            else if (user != null && endedOn != null)
                              Text(
                                t.subscriptionEndedOn(user.storeName, _date.format(endedOn.toLocal())),
                                style: const TextStyle(fontSize: 15, color: HisbahColors.inkMuted),
                              ),
                            const SizedBox(height: 16),
                            if (_failure != null) ...[
                              MessageBanner(
                                icon: Icons.warning_amber_rounded,
                                text: _failure is NetworkFailure ? t.networkError : t.serverError,
                                detail: _failure!.reference == null ? null : t.serverReference(_failure!.reference!),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (_stillInactive) ...[
                              MessageBanner(
                                icon: Icons.schedule,
                                tone: StatusTone.pending,
                                text: apple ? t.iosStillInactive : t.subscriptionStillInactive,
                              ),
                              const SizedBox(height: 12),
                            ],
                            MessageBanner(
                              icon: Icons.verified_user_outlined,
                              tone: StatusTone.paid,
                              text: apple ? t.iosDataSafe : t.subscriptionDataSafe,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              apple ? t.iosHowTo : t.subscriptionHowTo,
                              key: const Key('subscription.howTo'),
                              style: const TextStyle(fontSize: 14, height: 1.6, color: HisbahColors.inkMuted),
                            ),
                            if (supportNumber != null) ...[
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                key: const Key('subscription.support'),
                                onPressed: () => _contactSupport(supportNumber, user),
                                icon: const Icon(Icons.support_agent_outlined),
                                label: Text(t.subscriptionContactSupport),
                              ),
                              if (_supportFailed) ...[
                                const SizedBox(height: 8),
                                MessageBanner(
                                  icon: Icons.warning_amber_rounded,
                                  text: t.subscriptionWhatsappFailed(_localNumber(supportNumber)),
                                ),
                              ],
                            ],
                            const SizedBox(height: 8),
                            OutlinedButton(
                              key: const Key('subscription.checkAgain'),
                              onPressed: _checking ? null : () => _check(userAsked: true),
                              child: Text(_checking ? t.subscriptionChecking : t.subscriptionCheckAgain),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              key: const Key('subscription.logout'),
                              onPressed: _checking ? null : () => ref.read(sessionProvider.notifier).logout(),
                              child: Text(t.logout),
                            ),
                            // Account deletion stays reachable without a subscription (Google Play).
                            TextButton(
                              key: const Key('subscription.deleteAccount'),
                              style: TextButton.styleFrom(foregroundColor: HisbahColors.danger),
                              onPressed: _checking ? null : () => pushScreen<void>(context, const DeleteAccountScreen()),
                              child: Text(t.deleteAccountTitle),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 970592288354 → 0592288354 (how a Palestinian number is read and dialled locally).
String _localNumber(String digits) => digits.startsWith('970') ? '0${digits.substring(3)}' : digits;
