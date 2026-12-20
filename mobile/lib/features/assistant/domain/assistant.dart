/// The smart assistant (2.0): the server talks to Gemini and answers with a reply and, for anything
/// that would change the shop, action cards. Nothing changes until the person confirms a card; the
/// app then does it through its own screens and repositories (offline queue, stock, printing).
library;

/// What a card asks to do. Unknown types from a newer server show but cannot be confirmed.
enum AssistantActionType {
  sale('sale'),
  updateProduct('update_product'),
  adjustStock('adjust_stock'),
  addProduct('add_product'),
  addCustomer('add_customer'),
  addDebt('add_debt'),
  recordPayment('record_payment'),
  addBatch('add_batch'),
  addVariants('add_variants'),
  goodsReceipt('goods_receipt'),
  unknown('');

  const AssistantActionType(this.apiValue);

  final String apiValue;

  /// Confirming it opens another screen (the till, a payment, the goods screen).
  bool get opensScreen => this == sale || this == recordPayment || this == goodsReceipt;

  static AssistantActionType parse(Object? value) =>
      values.firstWhere((t) => t.apiValue == value && t != unknown, orElse: () => unknown);
}

/// Where a card stands. Done, cancelled and failed are reported to the assistant with the next message.
enum ActionStatus { waiting, running, done, cancelled, failed }

class AssistantAction {
  const AssistantAction({
    required this.id,
    required this.type,
    required this.title,
    required this.lines,
    required this.payload,
    this.status = ActionStatus.waiting,
    this.detail,
  });

  factory AssistantAction.fromJson(Map<String, dynamic> json) => AssistantAction(
    id: json['id'] as String? ?? '',
    type: AssistantActionType.parse(json['type']),
    title: json['title'] as String? ?? '',
    lines: [for (final line in json['lines'] as List<dynamic>? ?? const []) '$line'],
    payload: Map<String, dynamic>.from(json['payload'] as Map? ?? const {}),
  );

  final String id;
  final AssistantActionType type;
  final String title;
  final List<String> lines;
  final Map<String, dynamic> payload;
  final ActionStatus status;

  /// What happened (the reason it failed, or a short result), shown under the card.
  final String? detail;

  bool get open => status == ActionStatus.waiting;

  AssistantAction withStatus(ActionStatus status, {String? detail}) => AssistantAction(
    id: id,
    type: type,
    title: title,
    lines: lines,
    payload: payload,
    status: status,
    detail: detail,
  );

  /// The note the server passes to the assistant about this card, or null while it is still open.
  Map<String, Object?>? toEvent() => switch (status) {
    ActionStatus.done => {'action_id': id, 'status': 'done', 'detail': ?_short(detail)},
    ActionStatus.cancelled => {'action_id': id, 'status': 'cancelled'},
    ActionStatus.failed => {'action_id': id, 'status': 'failed', 'detail': ?_short(detail)},
    _ => null,
  };

  static String? _short(String? text) => text == null || text.length <= 300 ? text : text.substring(0, 300);
}

/// One entry of the conversation on screen.
sealed class ChatEntry {
  const ChatEntry();
}

final class UserEntry extends ChatEntry {
  const UserEntry(this.text);

  final String text;
}

final class AssistantEntry extends ChatEntry {
  const AssistantEntry(this.text, {this.actions = const []});

  final String text;
  final List<AssistantAction> actions;

  AssistantEntry withAction(AssistantAction action) => AssistantEntry(
    text,
    actions: [for (final a in actions) a.id == action.id ? action : a],
  );
}

/// A message that could not be sent; «إعادة المحاولة» sends it again.
final class ErrorEntry extends ChatEntry {
  const ErrorEntry(this.text, {required this.retryMessage});

  final String text;
  final String retryMessage;
}

class AssistantReply {
  const AssistantReply({required this.conversationId, required this.reply, required this.actions, this.remainingToday});

  factory AssistantReply.fromJson(Map<String, dynamic> json) => AssistantReply(
    conversationId: json['conversation_id'] as String? ?? '',
    reply: json['reply'] as String? ?? '',
    actions: [
      for (final row in json['actions'] as List<dynamic>? ?? const [])
        AssistantAction.fromJson(Map<String, dynamic>.from(row as Map)),
    ],
    remainingToday: (json['remaining_today'] as num?)?.toInt(),
  );

  final String conversationId;
  final String reply;
  final List<AssistantAction> actions;
  final int? remainingToday;
}

class AssistantStatus {
  const AssistantStatus({required this.enabled, this.dailyLimit});

  factory AssistantStatus.fromJson(Map<String, dynamic> json) => AssistantStatus(
    enabled: json['enabled'] == true,
    dailyLimit: (json['daily_limit'] as num?)?.toInt(),
  );

  final bool enabled;
  final int? dailyLimit;
}
