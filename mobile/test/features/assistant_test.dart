import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/core/money/fixed_point.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/assistant/domain/assistant.dart';
import 'package:smartshop/features/assistant/presentation/assistant_screen.dart';
import 'package:smartshop/features/assistant/presentation/assistant_consent.dart';
import 'package:smartshop/features/assistant/presentation/haseeb_mascot.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/auth/domain/app_user.dart';
import 'package:smartshop/features/auth/domain/registration_form.dart';
import 'package:smartshop/features/goods/domain/goods.dart';
import 'package:smartshop/features/products/domain/product.dart';
import 'package:smartshop/l10n/app_localizations.dart';

import '../support/fake_api.dart';
import 'products_test.dart' show productJson;

/// 2.0: the kind of shop, pharmacy and clothing details, and the smart assistant.
void main() {
  group('shop type', () {
    test('the signed-in user carries the kind of shop; an older server means a grocery', () {
      final json = userJson();
      final pharmacy = AppUser.fromJson({
        ...json,
        'store': {...json['store'] as Map<String, dynamic>, 'business_type': 'pharmacy'},
      });
      expect(pharmacy.businessType, BusinessType.pharmacy);
      expect(pharmacy.businessType.tracksExpiry, isTrue);
      expect(pharmacy.businessType.sellsVariants, isFalse);
      expect(AppUser.fromJson(pharmacy.toJson()).businessType, BusinessType.pharmacy, reason: 'kept on the phone');
      expect(AppUser.fromJson(json).businessType, BusinessType.grocery);
      expect(BusinessType.parse('spaceship'), BusinessType.grocery);
      expect(BusinessType.clothing.sellsVariants, isTrue);
    });

    test('sign-up sends the kind of shop', () {
      final draft = RegistrationDraft()
        ..storeName = 'صيدلية الشفاء'
        ..ownerName = 'أحمد'
        ..phone = '0599123456'
        ..city = 'غزة'
        ..street = 'الرمال'
        ..password = 'secret12'
        ..passwordConfirmation = 'secret12';
      expect(draft.toRequest()['business_type'], 'grocery');
      draft.businessType = BusinessType.clothing;
      expect(draft.toRequest()['business_type'], 'clothing');
    });
  });

  group('product details', () {
    test('active ingredient, size, colour and model survive the phone catalog shape', () {
      final product = Product.fromJson({
        ...productJson(id: 7),
        'generic_name': 'باراسيتامول',
        'size': 'L',
        'color': 'أسود',
        'group_id': 3,
      });
      expect(product.isVariant, isTrue);
      final again = Product.fromJson(product.toJson());
      expect([again.genericName, again.size, again.color, again.groupId], ['باراسيتامول', 'L', 'أسود', 3]);
      expect(Product.fromJson(productJson(id: 8)).isVariant, isFalse);
    });

    test('a delivery line sends its expiry date only when one was picked, and keeps it when priced', () {
      const line = GoodsLine(name: 'بنادول', kind: GoodsKind.carton, sellingPrice: '12.00', barcode: '6291', cartons: 2, packSize: 10);
      expect(line.toApi().containsKey('expiry_date'), isFalse);
      const dated = GoodsLine(
        name: 'بنادول',
        kind: GoodsKind.carton,
        sellingPrice: '12.00',
        barcode: '6291',
        cartons: 2,
        packSize: 10,
        expiryDate: '2027-05-01',
      );
      expect(dated.withPrices(buy: Money.parse('80')).toApi()['expiry_date'], '2027-05-01');
    });
  });

  group('assistant cards', () {
    test('a reply brings its cards; an unknown kind shows but cannot be confirmed', () {
      final reply = AssistantReply.fromJson({
        'conversation_id': 'c1',
        'reply': 'جهزت لك التعديل',
        'remaining_today': 79,
        'actions': [
          {'id': 'a1', 'type': 'update_product', 'title': 'تعديل صنف', 'lines': ['السعر: 4 ← 5'], 'payload': {'product_id': 9}},
          {'id': 'a2', 'type': 'launch_rocket', 'title': '؟', 'lines': [], 'payload': {}},
        ],
      });
      expect(reply.actions.map((a) => a.type), [AssistantActionType.updateProduct, AssistantActionType.unknown]);
      expect(reply.remainingToday, 79);
    });

    test('only settled cards are reported, with a short reason', () {
      final action = AssistantAction.fromJson({'id': 'a1', 'type': 'sale', 'title': 'فاتورة', 'lines': [], 'payload': {}});
      expect(action.toEvent(), isNull);
      expect(action.withStatus(ActionStatus.cancelled).toEvent(), {'action_id': 'a1', 'status': 'cancelled'});
      final failed = action.withStatus(ActionStatus.failed, detail: 'x' * 400).toEvent()!;
      expect(failed['status'], 'failed');
      expect((failed['detail']! as String).length, 300);
    });
  });

  testWidgets('«حسيب» moves through all four moods with motion on, and stops when he leaves', (tester) async {
    final mood = ValueNotifier(HaseebMood.idle);
    addTearDown(mood.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(
          child: ValueListenableBuilder(
            valueListenable: mood,
            builder: (_, m, _) => HaseebMascot(mood: m, size: 160),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(HaseebMascot)), const Size(160, 176));
    for (final m in [...HaseebMood.values, HaseebMood.idle]) {
      mood.value = m;
      // Halfway through the change, then well into the mood's own loop (a blink, a sigh, a pulse).
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(RegExp('^حسيب')), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse, reason: 'no ticker left running');
  });

  group('assistant screen', () {
    late FakeApi api;

    // Signed in, and already agreed to the assistant sending data to Google (assistant_consent_test.dart asks).
    setUp(() => api = FakeApi()..on('GET /me', meOk()));

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            keyValueStoreProvider.overrideWithValue(
              MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok', assistantConsentKey(1): '2026-12-21T00:00:00Z'}),
            ),
            httpAdapterProvider.overrideWithValue(api),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            // «حسيب» floats and blinks for ever; with motion off (as on a phone set to reduce it)
            // he only changes pose, so the screen can settle.
            builder: (context, child) =>
                MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
            home: const AssistantScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    FakeResponse reply(String text, {List<Map<String, Object?>> actions = const []}) => FakeResponse(200, {
      'data': {'conversation_id': '4b0f4a52-8d43-4c4b-9a43-6a4d7f1e2c11', 'reply': text, 'actions': actions, 'remaining_today': 5},
    });

    HaseebMood moodOf(WidgetTester tester, String key) => tester.widget<HaseebMascot>(find.byKey(Key(key))).mood;

    testWidgets('«حسيب» greets, gets bored when left alone, wakes on typing, and talks when a reply lands', (tester) async {
      api.on('POST /assistant/messages', reply('عندك صنفين ناقصين.'));
      await pump(tester);

      expect(find.byKey(const Key('assistant.haseebBar')), findsNothing, reason: 'the welcome shows him large');
      expect(moodOf(tester, 'assistant.haseeb'), HaseebMood.talking, reason: 'a hello when the chat opens');
      expect(find.bySemanticsLabel('حسيب عم يحكي'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(moodOf(tester, 'assistant.haseeb'), HaseebMood.idle);
      await tester.pump(const Duration(seconds: 30));
      expect(moodOf(tester, 'assistant.haseeb'), HaseebMood.bored);

      await tester.enterText(find.byKey(const Key('assistant.input')), 'شو الناقص');
      await tester.pump();
      expect(moodOf(tester, 'assistant.haseeb'), HaseebMood.idle, reason: 'typing wakes him');

      await tester.tap(find.byKey(const Key('assistant.send')));
      await tester.pumpAndSettle();
      expect(find.text('عندك صنفين ناقصين.'), findsOneWidget);
      expect(find.byKey(const Key('assistant.haseeb')), findsNothing);
      expect(moodOf(tester, 'assistant.haseebBar'), HaseebMood.talking, reason: 'by the title once the chat runs');
      await tester.pump(const Duration(seconds: 2));
      expect(moodOf(tester, 'assistant.haseebBar'), HaseebMood.idle);
    });

    testWidgets('a price change happens only after «تأكيد», and the assistant hears that it was done', (tester) async {
      api.onSequence('POST /assistant/messages', [
        reply('جهزت لك تعديل السعر، أكّد إذا تمام.', actions: [
          {
            'id': '9d1c3c1e-2f7a-4b9e-8a51-0c6f3b9d2a10',
            'type': 'update_product',
            'title': 'تعديل صنف',
            'lines': ['سكر 1 كيلو', 'سعر البيع: 4.00 ← 5.00'],
            'payload': {
              'product_id': 9,
              'changes': {'selling_price': '5.00'},
            },
          },
        ]),
        reply('تمام، صار السعر 5.'),
      ]);
      api.on('PATCH /products/9', FakeResponse(200, {'data': {...productJson(id: 9, name: 'سكر 1 كيلو'), 'selling_price': '5.00'}}));

      await pump(tester);
      expect(find.text(tester.element(find.byType(AssistantScreen)).l10n.asSuggestLow), findsOneWidget);

      await tester.enterText(find.byKey(const Key('assistant.input')), 'خلي سعر السكر 5');
      await tester.pump();
      await tester.tap(find.byKey(const Key('assistant.send')));
      await tester.pumpAndSettle();

      expect(find.text('سعر البيع: 4.00 ← 5.00'), findsOneWidget);
      expect(api.requestsTo('PATCH /products/9'), isEmpty, reason: 'nothing changes before the confirmation');
      expect(find.text('باقي 5 رسالة اليوم'), findsOneWidget);

      await tester.tap(find.byKey(const Key('assistant.confirm.9d1c3c1e-2f7a-4b9e-8a51-0c6f3b9d2a10')));
      await tester.pumpAndSettle();
      expect(api.requestsTo('PATCH /products/9').single.data, {'selling_price': '5.00'});
      expect(find.text('تم'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('assistant.input')), 'شكراً');
      await tester.pump();
      await tester.tap(find.byKey(const Key('assistant.send')));
      await tester.pumpAndSettle();
      final second = api.requestsTo('POST /assistant/messages').last.data as Map;
      expect(second['conversation_id'], '4b0f4a52-8d43-4c4b-9a43-6a4d7f1e2c11');
      expect((second['events'] as List).single, containsPair('status', 'done'));
      expect(find.text('تمام، صار السعر 5.'), findsOneWidget);
    });

    testWidgets('a cancelled card sends nothing to the shop, and a busy assistant can be asked again', (tester) async {
      api.onSequence('POST /assistant/messages', [
        reply('بدك أسجل الدين؟', actions: [
          {
            'id': '1e0a3a7b-5c55-4d8e-9a0b-2b7f3e6c1d22',
            'type': 'add_debt',
            'title': 'دين قديم على زبون',
            'lines': ['أبو أحمد', 'المبلغ: 20 ₪'],
            'payload': {'customer_id': 4, 'customer_name': 'أبو أحمد', 'amount': '20.00'},
          },
        ]),
        envelope(429, 'ASSISTANT_BUSY', message: 'المساعد مشغول، جرّب بعد دقيقة.'),
        reply('ولا يهمك.'),
      ]);

      await pump(tester);
      await tester.enterText(find.byKey(const Key('assistant.input')), 'سجل على أبو أحمد 20');
      await tester.pump();
      await tester.tap(find.byKey(const Key('assistant.send')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assistant.cancel.1e0a3a7b-5c55-4d8e-9a0b-2b7f3e6c1d22')));
      await tester.pumpAndSettle();
      expect(find.text('ملغاة'), findsOneWidget);
      expect(api.requests.where((r) => r.path.contains('debt')), isEmpty);

      await tester.enterText(find.byKey(const Key('assistant.input')), 'خلص');
      await tester.pump();
      await tester.tap(find.byKey(const Key('assistant.send')));
      await tester.pumpAndSettle();
      expect(find.text('المساعد مشغول، جرّب بعد دقيقة.'), findsOneWidget);

      await tester.tap(find.text(tester.element(find.byType(AssistantScreen)).l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text('ولا يهمك.'), findsOneWidget);
      final retried = api.requestsTo('POST /assistant/messages').last.data as Map;
      expect(retried['message'], 'خلص');
      expect((retried['events'] as List).single, containsPair('status', 'cancelled'),
          reason: 'the failed try did not deliver the note, so the retry carries it');
    });

    testWidgets('«أكّد» said or typed confirms the waiting card without a message; «لا» cancels the next', (tester) async {
      api.onSequence('POST /assistant/messages', [
        reply('جهزت بطاقتين.', actions: [
          {
            'id': 'card-price',
            'type': 'update_product',
            'title': 'تعديل صنف',
            'lines': ['سكر 1 كيلو', 'سعر البيع: 4.00 ← 5.00'],
            'payload': {
              'product_id': 9,
              'changes': {'selling_price': '5.00'},
            },
          },
          {
            'id': 'card-debt',
            'type': 'add_debt',
            'title': 'دين قديم على زبون',
            'lines': ['أبو أحمد', 'المبلغ: 20 ₪'],
            'payload': {'customer_id': 4, 'customer_name': 'أبو أحمد', 'amount': '20.00'},
          },
        ]),
        reply('تمام.'),
      ]);
      api.on('PATCH /products/9', FakeResponse(200, {'data': {...productJson(id: 9, name: 'سكر 1 كيلو'), 'selling_price': '5.00'}}));

      Future<void> say(String words) async {
        await tester.enterText(find.byKey(const Key('assistant.input')), words);
        await tester.pump();
        await tester.tap(find.byKey(const Key('assistant.send')));
        await tester.pumpAndSettle();
      }

      await pump(tester);
      await say('خلي السكر 5 وسجل على أبو أحمد 20');
      expect(find.text(tester.element(find.byType(AssistantScreen)).l10n.asSayConfirm), findsNWidgets(2));

      await say('أكّد');
      expect(api.requestsTo('PATCH /products/9').single.data, {'selling_price': '5.00'});
      expect(api.requestsTo('POST /assistant/messages'), hasLength(1), reason: '«أكّد» is answered on the phone');

      await say('لا');
      expect(find.text('ملغاة'), findsOneWidget);
      expect(api.requests.where((r) => r.path.contains('debt')), isEmpty);

      // No card waits now: the same kind of word is an ordinary message.
      await say('تمام');
      expect((api.requestsTo('POST /assistant/messages').last.data as Map)['message'], 'تمام');
    });

    testWidgets('a goods card opens «تسجيل بضاعة» filled in, and asks for the barcode a new item lacks', (tester) async {
      api.on('GET /suppliers', const FakeResponse(200, {'data': []}));
      api.on(
        'POST /assistant/messages',
        reply('جهزت البضاعة.', actions: [
          {
            'id': 'card-goods',
            'type': 'goods_receipt',
            'title': 'تسجيل بضاعة',
            'lines': ['المورد: شركة النور', 'بيبسي: 5 كرتونة × 24 بـ 60.00 ₪', 'شيبس: 30 قطعة بـ 1.20 ₪'],
            'payload': {
              'supplier_name': 'شركة النور',
              'lines': [
                {'kind': 'carton', 'product_id': 3, 'name': 'بيبسي', 'barcode': '7290001', 'cartons': 5, 'pack_size': 24, 'loose_pieces': 0, 'selling_price': '3.00', 'buy_price': '60.00', 'carton_price': '65.00'},
                {'kind': 'carton', 'product_id': null, 'name': 'شيبس', 'barcode': null, 'cartons': 30, 'pack_size': 1, 'loose_pieces': 0, 'selling_price': '2.00', 'buy_price': '1.20', 'carton_price': null},
              ],
            },
          },
        ]),
      );

      await pump(tester);
      await tester.enterText(find.byKey(const Key('assistant.input')), 'استلمت من شركة النور');
      await tester.pump();
      await tester.tap(find.byKey(const Key('assistant.send')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('assistant.confirm.card-goods')));
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(Scaffold).last).l10n;
      expect(find.text(l10n.goodsTitle), findsOneWidget);
      expect(find.text('بيبسي'), findsOneWidget);
      expect(find.text('شيبس'), findsOneWidget);
      expect(find.text(l10n.goodsLineNoBarcode), findsOneWidget);

      await tester.tap(find.byKey(const Key('goods.toSupplier')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.goodsAddBarcodes), findsOneWidget, reason: 'a carton line needs its barcode before the supplier step');
      expect(api.requests.where((r) => r.path.contains('purchases')), isEmpty);
    });
  });
}

extension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
