import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/presentation/subscription_expired_screen.dart' show externalLinkLauncherProvider;

/// Where this phone remembers that [userId] agreed to the assistant sending data to Google. Per
/// user, so a second person signing in on the same phone is asked again.
String assistantConsentKey(int userId) => 'assistant.geminiConsent.$userId';

/// Asks once, before the first use of the assistant, whether Hisbah may send the user's questions
/// and the shop data a reply needs to Google Gemini; true when the user agreed (now or before).
///
/// App Store Guideline 5.1.2(i) (since November 2025): an app must say in the app, not only in its
/// privacy policy, what personal data goes to a third-party AI and to whom, and get explicit
/// permission before the first send. The wording follows the privacy page (PR #98). Nothing reaches
/// the assistant until this returns true; declining leaves the rest of the app as it was.
Future<bool> ensureAssistantConsent(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final session = container.read(sessionProvider);
  if (session is! SignedIn) return false;
  final store = container.read(keyValueStoreProvider);
  final key = assistantConsentKey(session.user.id);
  if (await store.read(key) != null) return true;
  if (!context.mounted) return false;

  final agreed = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => const AssistantConsentSheet(),
  );
  if (agreed != true) return false;
  await store.write(key, DateTime.now().toUtc().toIso8601String());
  return true;
}

/// Whether the signed-in user has agreed, without asking.
Future<bool> hasAssistantConsent(WidgetRef ref) async {
  final session = ref.read(sessionProvider);
  if (session is! SignedIn) return false;
  return await ref.read(keyValueStoreProvider).read(assistantConsentKey(session.user.id)) != null;
}

/// The user takes the yes back: nothing more is sent, and the sheet asks again next time.
Future<void> withdrawAssistantConsent(WidgetRef ref) async {
  final session = ref.read(sessionProvider);
  if (session is! SignedIn) return;
  await ref.read(keyValueStoreProvider).delete(assistantConsentKey(session.user.id));
}

/// What is sent, to whom, and the choice. Two buttons of equal standing: agreeing is not the only
/// way out, and «ليس الآن» asks again next time.
class AssistantConsentSheet extends ConsumerWidget {
  const AssistantConsentSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    const body = TextStyle(fontSize: 15, height: 1.6);

    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(icon, size: 20, color: HisbahColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: body)),
        ],
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('assistant.consent'),
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(t.asConsentTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
            Text(t.asConsentLead, style: body),
            const SizedBox(height: 12),
            point(Icons.chat_bubble_outline_rounded, t.asConsentText),
            point(Icons.storefront_outlined, t.asConsentShopData),
            const SizedBox(height: 4),
            Text(t.asConsentGoogle, style: body.copyWith(fontSize: 14, color: HisbahColors.inkMuted)),
            if (Env.privacyPolicyUrl.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('assistant.consent.privacy'),
                  onPressed: () => ref.read(externalLinkLauncherProvider)(Uri.parse(Env.privacyPolicyUrl)),
                  child: Text(t.asConsentPrivacy),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('assistant.consent.agree'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.asConsentAgree),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('assistant.consent.decline'),
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.asConsentDecline),
            ),
          ],
        ),
      ),
    );
  }
}
