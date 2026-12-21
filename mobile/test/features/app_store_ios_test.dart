import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/config/store_rules.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/auth/presentation/register_screen.dart';
import 'package:smartshop/features/auth/presentation/subscription_expired_screen.dart';
import 'package:smartshop/features/auth/presentation/welcome_flow.dart';

import '../support/fake_api.dart';

/// App Store Review Guideline 3.1.1 on the iPhone build: Hisbah's plans are sold by hand outside the
/// app, so iOS never shows a subscription, a trial countdown, a renewal path, a support contact about
/// the account or the web back office (which sells the plans). The free debt notebook keeps working.
///
/// Every other test runs as Android (flutter_test's default platform), which keeps the Google Play
/// behaviour covered; these run as iOS.
void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  /// Words that would tell a reviewer the app is paid outside the App Store.
  final forbidden = RegExp('اشتراك|تجريبي|تجربة مجانية|تجديد|جدّد|باقة|واتساب|شيكل|₪');

  late FakeApi api;
  late MemoryKeyValueStore disk;
  late List<Uri> opened;

  setUp(() {
    api = FakeApi();
    disk = MemoryKeyValueStore({welcomeSeenKey: '1'});
    opened = [];
    api.on('GET /dashboard', dashboardOk());
    api.on('GET /customers', const FakeResponse(200, {'data': []}));
    // The server still has a support number: iOS must not offer it.
    api.on('GET /subscription', subscriptionOk());
  });

  Future<void> pumpApp(WidgetTester tester, {FakeResponse? me}) async {
    if (me != null) {
      disk.values[AuthRepository.tokenKey] = '1|tok';
      api.on('GET /me', me);
    }
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          keyValueStoreProvider.overrideWithValue(disk),
          httpAdapterProvider.overrideWithValue(api),
          externalLinkLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
        child: const SmartShopApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder key(String k) => find.byKey(Key(k));

  test('the rule is on for iOS only', () {
    expect(StoreRules.appleReviewSafe, isFalse, reason: 'flutter_test runs as Android by default');
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      expect(StoreRules.appleReviewSafe, isTrue);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a store without access: neutral screen, no support button, end date or subscription wording', (tester) async {
    await pumpApp(tester, me: meOk(hasAccess: false));

    expect(find.byType(SubscriptionExpiredScreen), findsOneWidget);
    expect(find.text('أقسام المتجر غير مفعّلة الآن'), findsOneWidget);
    expect(find.text('بياناتك محفوظة كما هي: الزبائن والديون والمبيعات والمخزن.'), findsOneWidget);
    expect(key('subscription.support'), findsNothing);
    expect(find.textContaining('20/10/2026'), findsNothing);
    expect(find.textContaining(forbidden), findsNothing);
    expect(find.textContaining('970599000000'), findsNothing);

    // Still there: check again, sign out, and account deletion (App Store 5.1.1(v)).
    expect(key('subscription.logout'), findsOneWidget);
    expect(key('subscription.deleteAccount'), findsOneWidget);
    await tap(tester, key('subscription.checkAgain'));
    expect(find.text('لم يُفعَّل المتجر بعد.'), findsOneWidget);
    expect(find.textContaining(forbidden), findsNothing);
    expect(opened, isEmpty);
  }, variant: ios);

  testWidgets('after the trial the free debt notebook still works, with no trial or support wording', (tester) async {
    await pumpApp(tester, me: meOk(hasAccess: false, freeNotebook: true));

    // The notebook: its banner and adding a customer.
    expect(key('customers.notebookBanner'), findsOneWidget);
    expect(find.text('دفتر الديون مفتوح لك مجاناً.'), findsOneWidget);
    expect(key('customers.add'), findsOneWidget);
    expect(find.textContaining(forbidden), findsNothing);

    // A locked tab: what is not active, no support button even though the server has a number.
    await tap(tester, key('nav.pos'));
    expect(key('notebook.locked'), findsOneWidget);
    expect(find.text('أقسام المتجر غير مفعّلة الآن'), findsOneWidget);
    expect(key('notebook.support'), findsNothing);
    expect(key('notebook.checkAgain'), findsOneWidget);
    expect(find.textContaining(forbidden), findsNothing);

    await tap(tester, key('notebook.open'));
    expect(key('customers.notebookBanner'), findsOneWidget);
    expect(opened, isEmpty);
  }, variant: ios);

  testWidgets('More: no subscription row, notice settings or web back office link; support and deletion stay', (tester) async {
    await pumpApp(tester, me: meOk());
    await tap(tester, key('nav.more'));

    expect(key('more.password'), findsOneWidget);
    expect(key('more.subscription'), findsNothing);
    expect(key('more.notifications'), findsNothing);

    await tester.ensureVisible(key('more.deleteAccount'));
    await tester.pumpAndSettle();
    expect(key('more.guide'), findsOneWidget);
    expect(key('more.support'), findsOneWidget);
    expect(key('more.web'), findsNothing);
    expect(find.textContaining(forbidden), findsNothing);
    expect(opened, isEmpty);
  }, variant: ios);

  testWidgets('Home during the trial: no countdown', (tester) async {
    final ends = DateTime.now().toUtc().add(const Duration(days: 9, hours: 12)).toIso8601String();
    await pumpApp(tester, me: meOk(trialEndsAt: ends));

    expect(key('home.trial'), findsNothing);
    expect(find.textContaining('الفترة التجريبية'), findsNothing);
  }, variant: ios);

  testWidgets('registration does not announce a free trial', (tester) async {
    await pumpApp(tester);
    await tap(tester, key('login.register'));

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('ثلاث خطوات، ويصبح متجرك جاهزاً.'), findsOneWidget);
    expect(find.textContaining(forbidden), findsNothing);
  }, variant: ios);
}
