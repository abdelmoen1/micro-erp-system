import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/providers.dart';
import '../domain/app_user.dart';

/// Why the user is on the login screen (drives the message shown there).
enum SignedOutReason { none, sessionExpired }

sealed class SessionState {
  const SessionState();
}

/// Launch: a stored token is being checked with GET /me.
final class SessionRestoring extends SessionState {
  const SessionRestoring();
}

final class SignedOut extends SessionState {
  const SignedOut({this.reason = SignedOutReason.none, this.previousUserId});

  final SignedOutReason reason;

  /// Set when the session expired mid-use, so the same user can return to where they were.
  final int? previousUserId;
}

final class SignedIn extends SessionState {
  const SignedIn(this.user);

  final AppUser user;
}

/// The store's trial or paid subscription has ended. The session is kept (the token still works
/// for /me, /subscription and /logout); every business call is refused by the server until the
/// platform admin activates the subscription. Only the renewal screen is shown.
final class SubscriptionLapsed extends SessionState {
  const SubscriptionLapsed(this.user, {this.supportWhatsapp});

  final AppUser user;

  /// From the 403 details when known; the renewal screen also reads it from GET /subscription.
  final String? supportWhatsapp;
}

/// 403 USER_INACTIVE, STORE_REQUIRED or STORE_SUSPENDED: shown on the login screen until another
/// account signs in.
final class AccountBlocked extends SessionState {
  const AccountBlocked({required this.storeMissing, this.storeSuspended = false, this.platformAdmin = false});

  final bool storeMissing;

  /// The platform owner's account, which has no shop: its place is the website's admin pages.
  final bool platformAdmin;

  /// The platform admin suspended the store (not the user's own account).
  final bool storeSuspended;
}

/// Owns the session lifecycle (US-0205): restore on launch, login, registration, logout, and global
/// reactions to 401 / USER_INACTIVE / STORE_SUSPENDED / SUBSCRIPTION_EXPIRED from any API call.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    Future.microtask(_restore);
    return const SessionRestoring();
  }

  /// SignedIn (the whole app, or only the free debt notebook after the trial), or the renewal screen
  /// when the store has no access and the server keeps no free notebook.
  SessionState _signedIn(AppUser user) =>
      user.hasAccess || user.freeNotebook ? SignedIn(user) : SubscriptionLapsed(user);

  /// Like [_signedIn], except for the platform owner without a shop: the app has nothing to open
  /// for them, so the session ends here (token revoked) and the login screen points to the website.
  Future<SessionState> _open(AppUser user) async {
    if (!user.isPlatformOnly) return _signedIn(user);
    await ref.read(authRepositoryProvider).logout();
    return const AccountBlocked(storeMissing: true, platformAdmin: true);
  }

  Future<void> _restore() async {
    final repo = ref.read(authRepositoryProvider);
    if (await repo.readToken() == null) {
      state = const SignedOut();
      return;
    }
    try {
      state = await _open(await repo.me());
    } on Unauthenticated {
      // A guest's sample store ends after a few days: back to the start, not «session expired».
      final guest = (await repo.cachedUser())?.isGuest ?? false;
      await repo.clearLocalSession();
      state = guest ? const SignedOut() : const SignedOut(reason: SignedOutReason.sessionExpired);
    } on UserInactive {
      await repo.clearLocalSession();
      state = const AccountBlocked(storeMissing: false);
    } on StoreRequired {
      state = const AccountBlocked(storeMissing: true);
    } on StoreSuspended {
      await repo.clearLocalSession();
      state = const AccountBlocked(storeMissing: false, storeSuspended: true);
    } on ApiFailure {
      // Server unreachable: start offline with the cached user if there is one.
      final cached = await repo.cachedUser();
      state = cached != null ? await _open(cached) : const SignedOut();
    }
  }

  /// Signs in. Field and credential failures are rethrown for the login screen;
  /// account-level failures also move the whole app to the blocked state.
  /// [login] is the mobile number (or the e-mail of an older account).
  Future<void> login(String login, String password) async {
    final repo = ref.read(authRepositoryProvider);
    try {
      state = await _open(await repo.login(login.trim(), password));
    } on UserInactive {
      state = const AccountBlocked(storeMissing: false);
      rethrow;
    } on StoreRequired {
      await repo.clearLocalSession();
      state = const AccountBlocked(storeMissing: true);
      rethrow;
    } on StoreSuspended {
      await repo.clearLocalSession();
      state = const AccountBlocked(storeMissing: false, storeSuspended: true);
      rethrow;
    }
  }

  /// Creates the store and its owner (the server starts the free trial), then signs in.
  /// Validation, throttling and network failures are rethrown for the registration screen.
  Future<void> register(Map<String, String> fields) async {
    state = _signedIn(await ref.read(authRepositoryProvider).register(fields));
  }

  /// «جرّب كضيف»: signs in to a new sample store (the server fills it with a month of data).
  Future<void> startGuest() async {
    state = _signedIn(await ref.read(authRepositoryProvider).startGuest());
  }

  /// The account changed on the server (a new sign-in number): keep the session, show the new data.
  void updateUser(AppUser user) {
    if (state is SignedIn) state = _signedIn(user);
  }

  /// "Check again" on the renewal screen: back to the app once the subscription is active.
  /// Returns the server's current view of the subscription.
  Future<SubscriptionSummary> recheckSubscription() async {
    final repo = ref.read(authRepositoryProvider);
    final summary = await repo.subscription();
    if (summary.hasAccess) state = SignedIn(await repo.me());
    return summary;
  }

  /// GET /me again after the store changed (name, phone, address shown on receipts).
  Future<void> reloadUser() async {
    state = await _open(await ref.read(authRepositoryProvider).me());
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const SignedOut();
  }

  /// Called by the API client when an authenticated call returns 401, USER_INACTIVE,
  /// STORE_SUSPENDED or SUBSCRIPTION_EXPIRED.
  Future<void> onSessionFailure(ApiFailure failure) async {
    final current = state;
    if (failure is SubscriptionExpired) {
      // The session stays. With the free notebook the app keeps the customers tab and locks the
      // rest; without it, only the renewal screen until the subscription is activated.
      final user = switch (current) {
        SignedIn(:final user) => user,
        SubscriptionLapsed(:final user) => user,
        _ => null,
      };
      if (user == null) return;
      if (failure.freeNotebook) {
        // Already in the notebook: a locked call changes nothing (no rebuild of every screen).
        if (current is SignedIn && current.user.notebookOnly) return;
        state = SignedIn(user.withAccess(hasAccess: false, freeNotebook: true));
      } else {
        state = SubscriptionLapsed(user.withAccess(hasAccess: false, freeNotebook: false), supportWhatsapp: failure.supportWhatsapp);
      }
      return;
    }
    await ref.read(authRepositoryProvider).clearLocalSession();
    if (failure is UserInactive) {
      state = const AccountBlocked(storeMissing: false);
    } else if (failure is StoreSuspended) {
      state = const AccountBlocked(storeMissing: false, storeSuspended: true);
    } else if (current is SignedIn && current.user.isGuest) {
      // The sample store's time ran out while it was open.
      state = const SignedOut();
    } else if (current is SignedIn) {
      state = SignedOut(reason: SignedOutReason.sessionExpired, previousUserId: current.user.id);
    } else if (current is! SignedOut) {
      state = const SignedOut(reason: SignedOutReason.sessionExpired);
    }
  }
}
