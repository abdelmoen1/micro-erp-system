import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_failure.dart';
import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/hisbah_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../auth/application/session_controller.dart';
import '../sync/application/sync_engine.dart';

/// Guest mode: the visitor tries the whole app in a sample shop the server fills with a month of
/// data (POST /guest). Nothing here is real; leaving deletes the shop, and «أنشئ متجري» goes on to
/// registration with an empty store.

bool isGuest(WidgetRef ref) => switch (ref.watch(sessionProvider)) {
  SignedIn(:final user) => user.isGuest,
  _ => false,
};

/// On the sign-in screen, under «أنشئ متجرك»: opens a sample shop without signing up.
class GuestStartButton extends ConsumerStatefulWidget {
  const GuestStartButton({super.key, this.enabled = true});

  final bool enabled;

  @override
  ConsumerState<GuestStartButton> createState() => _GuestStartButtonState();
}

class _GuestStartButtonState extends ConsumerState<GuestStartButton> {
  bool _starting = false;
  String? _error;

  Future<void> _start(AppLocalizations t) async {
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      // The router leaves the sign-in screen for Home once the session is in.
      await ref.read(sessionProvider.notifier).startGuest();
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(
        () => _error = switch (failure) {
          NetworkFailure() => t.networkError,
          TooManyRequests() => t.tooManyAttempts,
          _ => failure.message ?? t.serverError,
        },
      );
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: HisbahColors.border)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(t.guestOr, style: const TextStyle(color: HisbahColors.inkSubtle)),
            ),
            const Expanded(child: Divider(color: HisbahColors.border)),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('login.guest'),
          onPressed: !widget.enabled || _starting ? null : () => _start(t),
          icon: _starting
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2))
              : const Icon(Icons.storefront_outlined),
          label: Text(_starting ? t.guestPreparing : t.guestTry),
        ),
        const SizedBox(height: 6),
        Text(
          _error ?? t.guestTryNote,
          key: const Key('login.guest.note'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: _error == null ? HisbahColors.inkSubtle : HisbahColors.danger),
        ),
      ],
    );
  }
}

/// Across the top of the app while in the sample shop, with the way out to a real store.
class GuestBanner extends ConsumerWidget {
  const GuestBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return ColoredBox(
      key: const Key('banner.guest'),
      color: HisbahColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
          child: Row(
            children: [
              const Icon(Icons.science_outlined, size: 20, color: HisbahColors.onPrimaryMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t.guestBanner,
                  style: const TextStyle(color: HisbahColors.onPrimary, fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                key: const Key('banner.guest.create'),
                onPressed: () => leaveGuest(context, ref, toRegister: true),
                style: TextButton.styleFrom(
                  foregroundColor: HisbahColors.primary,
                  backgroundColor: HisbahColors.onPrimary,
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Text(t.guestCreate, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks first, then deletes the sample shop (POST /logout does it on the server), clears what this
/// phone kept of it, and goes to registration ([toRegister]) or back to sign-in.
Future<void> leaveGuest(BuildContext context, WidgetRef ref, {required bool toRegister}) async {
  final t = AppLocalizations.of(context);
  final router = GoRouter.of(context);
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              toRegister ? t.guestLeaveTitle : t.guestExitTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              toRegister ? t.guestLeaveBody : t.guestExitBody,
              style: const TextStyle(fontSize: 15, height: 1.6, color: HisbahColors.inkMuted),
            ),
            const SizedBox(height: 18),
            FilledButton(
              key: const Key('guest.leave.confirm'),
              onPressed: () => Navigator.pop(sheet, true),
              child: Text(toRegister ? t.guestLeaveConfirm : t.guestExit),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('guest.leave.stay'),
              onPressed: () => Navigator.pop(sheet, false),
              child: Text(t.guestLeaveStay),
            ),
          ],
        ),
      ),
    ),
  );
  if (confirmed != true) return;

  // Sample sales waiting to be sent go with the sample shop.
  final store = ref.read(offlineStoreProvider);
  final session = ref.read(sessionProvider);
  if (await store.available) {
    if (session is SignedIn) await store.dropQueueOf(session.user.id);
    await store.clearCatalog();
  }
  ref.invalidate(syncEngineProvider);
  await ref.read(sessionProvider.notifier).logout();
  if (toRegister) router.go(Routes.register);
}
