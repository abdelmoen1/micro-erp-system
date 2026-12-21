import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/config/env.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/assistant/presentation/assistant_consent.dart';
import 'package:smartshop/features/assistant/presentation/assistant_screen.dart';
import 'package:smartshop/features/assistant/presentation/haseeb_dock.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/auth/presentation/subscription_expired_screen.dart' show externalLinkLauncherProvider;
import 'package:smartshop/l10n/app_localizations.dart';

import '../support/fake_api.dart';

/// App Store Guideline 5.1.2(i): before the first use of the assistant the app says what goes to
/// Google Gemini (the question, and customer names, phones and debts among the shop data) and asks.
/// Without a yes the chat does not open and nothing is sent. Android asks the same way.
void main() {
  late FakeApi api;
  late MemoryKeyValueStore disk;
  late List<Uri> opened;

  final sheet = find.byKey(const Key('assistant.consent'));
  final entry = find.byKey(const Key('more.assistant'));

  setUp(() {
    api = FakeApi();
    disk = MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok'});
    opened = [];
    api.on('GET /me', meOk());
    api.on('GET /dashboard', dashboardOk());
    api.on('GET /assistant', const FakeResponse(200, {'data': {'enabled': true, 'daily_limit': 80}}));
    HaseebDock.resetVisit();
  });

  // «حسيب» floats for ever over the tabs, so the screen never settles: step time forward instead.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openMore(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2280);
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
    await settle(tester);
    await tap(tester, find.byKey(const Key('nav.more')));
  }

  testWidgets('the first time: what goes to Google, and «ليس الآن» opens nothing and sends nothing', (tester) async {
    await openMore(tester);
    await tap(tester, entry);

    expect(sheet, findsOneWidget);
    expect(find.text('قبل أن تسأل المساعد'), findsOneWidget);
    expect(find.textContaining('Gemini من Google'), findsOneWidget);
    expect(find.textContaining('أسماء الزبائن وأرقام جوالاتهم وديونهم'), findsOneWidget);
    expect(find.textContaining('قد تستخدمها لتحسين خدماتها'), findsOneWidget);
    expect(find.byType(AssistantScreen), findsNothing);

    await tap(tester, find.byKey(const Key('assistant.consent.decline')));
    expect(sheet, findsNothing);
    expect(find.byType(AssistantScreen), findsNothing);
    expect(disk.values[assistantConsentKey(1)], isNull);
    expect(api.requestsTo('POST /assistant/messages'), isEmpty);

    // Not now is not never: the next tap asks again.
    await tap(tester, entry);
    expect(sheet, findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('agreeing opens the chat and is remembered: no sheet the next time', (tester) async {
    await openMore(tester);
    await tap(tester, entry);
    await tap(tester, find.byKey(const Key('assistant.consent.agree')));

    expect(find.byType(AssistantScreen), findsOneWidget);
    expect(disk.values[assistantConsentKey(1)], isNotNull);

    Navigator.of(tester.element(find.byType(AssistantScreen))).pop();
    await settle(tester);
    await tap(tester, entry);
    expect(sheet, findsNothing);
    expect(find.byType(AssistantScreen), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('the yes survives a restart for the same user, and not for another user on the phone', (tester) async {
    await openMore(tester);
    await tap(tester, entry);
    await tap(tester, find.byKey(const Key('assistant.consent.agree')));
    expect(find.byType(AssistantScreen), findsOneWidget);

    // The app is closed and opened again: same phone storage, same user.
    await tester.pumpWidget(const SizedBox());
    await openMore(tester);
    await tap(tester, entry);
    expect(sheet, findsNothing);
    expect(find.byType(AssistantScreen), findsOneWidget);

    // Another person signs in on this phone.
    await tester.pumpWidget(const SizedBox());
    api.on('GET /me', meOk(id: 2));
    await openMore(tester);
    await tap(tester, entry);
    expect(sheet, findsOneWidget);
    expect(find.byType(AssistantScreen), findsNothing);
  });

  testWidgets('withdrawing from the assistant closes it, forgets the yes, and the sheet asks again', (tester) async {
    disk.values[assistantConsentKey(1)] = '2026-12-21T00:00:00Z';
    await openMore(tester);
    await tap(tester, entry);
    expect(find.byType(AssistantScreen), findsOneWidget);

    await tap(tester, find.byKey(const Key('assistant.menu')));
    await tap(tester, find.byKey(const Key('assistant.withdrawConsent')));
    expect(find.byType(AssistantScreen), findsNothing);
    expect(disk.values[assistantConsentKey(1)], isNull);
    expect(find.textContaining('سُحبت الموافقة'), findsOneWidget);

    await tap(tester, entry);
    expect(sheet, findsOneWidget);
  });

  testWidgets('a message never reaches the assistant API without the yes, however the chat was opened', (tester) async {
    api.on('POST /assistant/messages', const FakeResponse(200, {
      'data': {'conversation_id': '4b0f4a52-8d43-4c4b-9a43-6a4d7f1e2c11', 'reply': 'تمام', 'actions': [], 'remaining_today': 5},
    }));
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // The screen itself, not through openAssistant.
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [keyValueStoreProvider.overrideWithValue(disk), httpAdapterProvider.overrideWithValue(api)],
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
          home: const AssistantScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> send(String text) async {
      await tester.enterText(find.byKey(const Key('assistant.input')), text);
      await tester.pump();
      await tester.tap(find.byKey(const Key('assistant.send')));
      await tester.pumpAndSettle();
    }

    await send('شو الناقص');
    expect(sheet, findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('assistant.consent.decline')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('assistant.consent.decline')));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(api.requestsTo('POST /assistant/messages'), isEmpty);

    await send('شو الناقص');
    expect(sheet, findsOneWidget, reason: 'declined: asked again');
    await tester.ensureVisible(find.byKey(const Key('assistant.consent.agree')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('assistant.consent.agree')));
    await tester.pumpAndSettle();
    expect(api.requestsTo('POST /assistant/messages'), hasLength(1));
    expect(disk.values[assistantConsentKey(1)], isNotNull);
  });

  testWidgets('the privacy policy opens from the sheet', (tester) async {
    await openMore(tester);
    await tap(tester, entry);
    await tap(tester, find.byKey(const Key('assistant.consent.privacy')));
    expect(opened.single, Uri.parse(Env.privacyPolicyUrl));
    expect(sheet, findsOneWidget, reason: 'reading the policy is not an answer');
  });
}
