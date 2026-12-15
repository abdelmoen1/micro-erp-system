import '../../../core/money/fixed_point.dart';

/// The customer's public debt statement link (POST /customers/{id}/statement-link): the page the
/// customer opens without signing in, the total it shows, and the numbers SMS and WhatsApp know
/// them by. The link is permanent: every new debt or repayment shows on it, and sending again sends
/// the same link (a customer who lost it gets it back).
class StatementLink {
  const StatementLink({
    required this.active,
    required this.url,
    required this.totalDue,
    this.whatsappPhone,
    this.smsPhone,
  });

  factory StatementLink.fromJson(Map<String, dynamic> json) => StatementLink(
    active: json['active'] == true,
    url: json['url'] as String?,
    totalDue: Money.parse(json['total_due'] as String? ?? '0.00'),
    whatsappPhone: json['whatsapp_phone'] as String?,
    smsPhone: json['sms_phone'] as String?,
  );

  final bool active;
  final String? url;
  final Money totalDue;

  /// International digits without `+` (059… → 97059…, other 05… → 9725…), as wa.me wants them;
  /// null when the saved number is not a mobile number.
  final String? whatsappPhone;

  /// The local mobile number (059…) for an SMS; null when the saved number is not a mobile number.
  final String? smsPhone;
}

/// `sms:<phone>?body=…`: the phone's messages app opens with [text] typed in for that number, and
/// the shop owner presses Send from their own SIM (nothing is sent from Hisbah, so no SMS gateway
/// and no new app permission). Without a usable [phone] the messages app asks for the number.
Uri smsUri({required String? phone, required String text}) =>
    Uri.parse('sms:${phone ?? ''}?body=${Uri.encodeComponent(text)}');

/// `https://wa.me/<phone>?text=…`: WhatsApp opens on that chat with [text] typed in, and the shop
/// owner presses Send. Without a usable [phone] WhatsApp asks which chat to use.
Uri whatsappUri({required String? phone, required String text}) =>
    Uri.parse('https://wa.me/${phone ?? ''}?text=${Uri.encodeComponent(text)}');

/// `1245.5` → `1,245.50`, for a message where the ₪ sign would flip around in right-to-left text.
String plainAmount(Money amount) {
  final api = amount.toApi();
  final negative = api.startsWith('-');
  final digits = negative ? api.substring(1) : api;
  final dot = digits.indexOf('.');
  final whole = dot < 0 ? digits : digits.substring(0, dot);
  final fraction = dot < 0 ? '00' : digits.substring(dot + 1).padRight(2, '0');
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  return '${negative ? '-' : ''}$grouped.$fraction';
}
