import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/money/fixed_point.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/auth/presentation/subscription_expired_screen.dart' show externalLinkLauncherProvider;
import 'package:smartshop/features/customers/domain/statement_link.dart';

import '../support/fake_api.dart';

const _link = 'https://hisbah-web.vercel.app/s/AbCdEfGhIjKlMnOpQrStUvWxYz0123456789abcdefg';

FakeResponse _linkOk({String? phone = '970599123456', String total = '1245.50', String? smsPhone = '0599123456'}) => FakeResponse(200, {
  'data': {
    'active': true,
    'url': _link,
    'issued_at': '2026-11-30T08:00:00.000000Z',
    'total_due': total,
    'whatsapp_phone': phone,
    'sms_phone': smsPhone,
  },
});

/// «إرسال الكشف على واتساب»: the customer's statement link in a WhatsApp chat with the customer,
/// typed in and never sent by the app; owners and managers renew or stop the link.
void main() {
  group('the wa.me link', () {
    test('opens the customer\'s own chat with the message typed in', () {
      final uri = whatsappUri(phone: '970599123456', text: 'مرحباً أبو محمد،\nالمبلغ: 12.00 شيكل\n$_link');
      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/970599123456');
      expect(uri.queryParameters['text'], 'مرحباً أبو محمد،\nالمبلغ: 12.00 شيكل\n$_link');
    });

    test('without a usable number WhatsApp asks which chat', () {
      final uri = whatsappUri(phone: null, text: 'x');
      expect(uri.toString(), 'https://wa.me/?text=x');
    });

    test('the sms: link types the text in for the customer\'s number', () {
      final uri = smsUri(phone: '0599123456', text: 'مرحباً، المستحق 12.00 شيكل: $_link');
      expect(uri.scheme, 'sms');
      expect(uri.path, '0599123456');
      expect(Uri.decodeComponent(uri.query.substring('body='.length)), 'مرحباً، المستحق 12.00 شيكل: $_link');
      // Spaces stay spaces (%20, not +), so the messages app shows the text as written.
      expect(uri.toString(), isNot(contains('+')));
      expect(smsUri(phone: null, text: 'x').toString(), 'sms:?body=x');
    });

    test('amounts read the same in right-to-left text', () {
      expect(plainAmount(Money.parse('1245.5')), '1,245.50');
      expect(plainAmount(Money.parse('7')), '7.00');
      expect(plainAmount(Money.parse('1000000.25')), '1,000,000.25');
    });
  });

  group('customer page', () {
    late FakeApi api;
    late List<Uri> opened;
    late bool launches;

    Future<void> pumpApp(WidgetTester tester, {String role = 'owner', bool guest = false}) async {
      api.on('GET /me', meOk(role: role, guest: guest));
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok'})),
            httpAdapterProvider.overrideWithValue(api),
            externalLinkLauncherProvider.overrideWithValue((uri) async {
              opened.add(uri);
              return launches;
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

    Future<void> openCustomer(WidgetTester tester) async {
      await tap(tester, find.byKey(const Key('nav.customers')));
      await tap(tester, find.byKey(const Key('customers.row.4')));
    }

    setUp(() {
      api = FakeApi();
      opened = [];
      launches = true;
      api.on('GET /dashboard', dashboardOk());
      api.on('GET /subscription', subscriptionOk(state: 'trial', hasAccess: true));
      api.on('GET /customers', const FakeResponse(200, {
        'data': [
          {'id': 4, 'name': 'أبو محمد', 'phone': '0599123456', 'credit_limit': null, 'status': 'active', 'balance': '1245.50', 'overdue': '0.00'},
        ],
      }));
      api.on('GET /customers/4/summary', const FakeResponse(200, {
        'data': {'remaining': '1245.50', 'overdue': '0.00', 'open_debts_count': 1, 'credit_limit': null},
      }));
      api.on('GET /debts', const FakeResponse(200, {
        'data': [
          {'id': 1, 'invoice_id': 12, 'source': 'sale', 'remaining_amount': '1245.50', 'due_date': null},
        ],
      }));
      api.on('GET /payments', const FakeResponse(200, {'data': []}));
    });

    testWidgets('the button opens WhatsApp on the customer\'s chat with the name, total and link', (tester) async {
      api.on('POST /customers/4/statement-link', _linkOk());
      await pumpApp(tester, role: 'employee');
      await openCustomer(tester);

      await tap(tester, find.byKey(const Key('customer.whatsapp')));

      // The link is asked for without renewing it, so the customer keeps the same link.
      expect(api.requestsTo('POST /customers/4/statement-link').single.data, isEmpty);
      final uri = opened.single;
      expect(uri.host, 'wa.me');
      expect(uri.path, '/970599123456');
      expect(
        uri.queryParameters['text'],
        'مرحباً أبو محمد،\nهذا كشف حسابك من Demo Shop.\nالمبلغ المستحق: 1,245.50 شيكل\nتفاصيل الفواتير: $_link',
      );
      // Nothing else was sent: no message API, no payment.
      expect(api.requests.where((r) => r.method != 'GET' && r.path != '/customers/4/statement-link'), isEmpty);
      expect(find.byKey(const Key('customer.whatsappNote')), findsOneWidget);
    });

    testWidgets('SMS is the main button: the messages app opens for the customer with the short text', (tester) async {
      api.on('POST /customers/4/statement-link', _linkOk(smsPhone: '0599123456'));
      await pumpApp(tester);
      await openCustomer(tester);

      await tap(tester, find.byKey(const Key('customer.sms')));

      // The same permanent link (no renew), typed in for the customer's number; nothing is sent.
      expect(api.requestsTo('POST /customers/4/statement-link').single.data, isEmpty);
      final uri = opened.single;
      expect(uri.scheme, 'sms');
      expect(uri.path, '0599123456');
      expect(
        Uri.decodeComponent(uri.query.substring('body='.length)),
        'مرحباً أبو محمد، كشف حسابك من Demo Shop: المستحق 1,245.50 شيكل. التفاصيل: $_link',
      );
      expect(find.text('يفتح تطبيق الرسائل والرسالة جاهزة، وأنت من يضغط «إرسال». الرابط ثابت للزبون: كل دين أو تسديد جديد يظهر فيه، وإذا ضاع منه أرسله مرة ثانية.'), findsOneWidget);

      // Lost it? The same button sends the same link again.
      opened.clear();
      await tap(tester, find.byKey(const Key('customer.sms')));
      expect(opened.single.toString(), uri.toString());
    });

    testWidgets('no messages app, or a number SMS cannot use, says what to do', (tester) async {
      api.on('POST /customers/4/statement-link', _linkOk(smsPhone: null));
      await pumpApp(tester);
      await openCustomer(tester);

      await tap(tester, find.byKey(const Key('customer.sms')));
      expect(opened.single.toString(), startsWith('sms:?body='));
      expect(find.text('رقم الزبون لا يصلح للرسائل، فاكتب الرقم في تطبيق الرسائل.'), findsOneWidget);

      launches = false;
      await tap(tester, find.byKey(const Key('customer.sms')));
      expect(find.text('تعذّر فتح تطبيق الرسائل على هذا الجوال.'), findsOneWidget);
    });

    testWidgets('a number WhatsApp cannot use, or no WhatsApp, says what to do', (tester) async {
      api.on('POST /customers/4/statement-link', _linkOk(phone: null));
      await pumpApp(tester);
      await openCustomer(tester);

      await tap(tester, find.byKey(const Key('customer.whatsapp')));
      expect(opened.single.toString(), startsWith('https://wa.me/?text='));
      expect(find.text('رقم الزبون لا يصلح لواتساب، فاختر محادثته بنفسك.'), findsOneWidget);

      launches = false;
      await tap(tester, find.byKey(const Key('customer.whatsapp')));
      expect(find.text('تعذّر فتح واتساب. تأكد أنه مثبت على الجوال.'), findsOneWidget);
    });

    testWidgets('a server refusal is shown and nothing opens', (tester) async {
      api.on('POST /customers/4/statement-link', const FakeResponse(500, {'message': 'x', 'code': 'SERVER_ERROR'}));
      await pumpApp(tester);
      await openCustomer(tester);

      await tap(tester, find.byKey(const Key('customer.whatsapp')));
      expect(opened, isEmpty);
      expect(find.byKey(const Key('customer.whatsappNote')), findsOneWidget);
      expect(find.text('يفتح واتساب على محادثة الزبون والرسالة جاهزة، وأنت من يضغط «إرسال».'), findsNothing);
    });

    testWidgets('no debt, no button', (tester) async {
      api.on('GET /customers/4/summary', const FakeResponse(200, {
        'data': {'remaining': '0.00', 'overdue': '0.00', 'open_debts_count': 0, 'credit_limit': null},
      }));
      api.on('GET /debts', const FakeResponse(200, {'data': []}));
      await pumpApp(tester);
      await openCustomer(tester);
      expect(find.byKey(const Key('customer.whatsapp')), findsNothing);
    });

    testWidgets('the owner renews or stops the link after a confirmation; an employee cannot', (tester) async {
      api.on('POST /customers/4/statement-link', _linkOk());
      api.on('DELETE /customers/4/statement-link', const FakeResponse(200, {
        'message': 'تم إيقاف رابط كشف الحساب.',
        'data': {'active': false, 'url': null, 'issued_at': null, 'total_due': '1245.50', 'whatsapp_phone': '970599123456'},
      }));
      await pumpApp(tester);
      await openCustomer(tester);

      await tap(tester, find.byKey(const Key('customer.statementMenu')));
      await tap(tester, find.byKey(const Key('customer.statementRenew')));
      expect(find.text('سيتوقف الرابط المرسل سابقاً فوراً، وتحتاج أن ترسل الرابط الجديد للزبون.'), findsOneWidget);
      await tap(tester, find.byKey(const Key('customer.statementConfirm')));
      expect(api.requestsTo('POST /customers/4/statement-link').single.data, {'renew': true});
      expect(find.text('جُدّد الرابط. أرسله للزبون من جديد.'), findsOneWidget);

      await tap(tester, find.byKey(const Key('customer.statementMenu')));
      await tap(tester, find.byKey(const Key('customer.statementStop')));
      await tap(tester, find.text('إلغاء'));
      expect(api.requestsTo('DELETE /customers/4/statement-link'), isEmpty, reason: 'cancelled');

      await tap(tester, find.byKey(const Key('customer.statementMenu')));
      await tap(tester, find.byKey(const Key('customer.statementStop')));
      await tap(tester, find.byKey(const Key('customer.statementConfirm')));
      expect(api.requestsTo('DELETE /customers/4/statement-link'), hasLength(1));
      expect(find.text('أُوقف رابط الكشف.'), findsOneWidget);
      expect(opened, isEmpty, reason: 'managing the link never opens WhatsApp');
    });

    testWidgets('a guest\'s sample shop has no WhatsApp button and no link menu', (tester) async {
      await pumpApp(tester, guest: true);
      await openCustomer(tester);
      expect(find.byKey(const Key('customer.pay')), findsOneWidget);
      expect(find.byKey(const Key('customer.whatsapp')), findsNothing);
      expect(find.byKey(const Key('customer.statementMenu')), findsNothing);
    });

    testWidgets('an employee sends but does not see the link menu', (tester) async {
      await pumpApp(tester, role: 'employee');
      await openCustomer(tester);
      expect(find.byKey(const Key('customer.whatsapp')), findsOneWidget);
      expect(find.byKey(const Key('customer.statementMenu')), findsNothing);
    });
  });
}
