import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/providers.dart';
import '../data/assistant_repository.dart';
import '../domain/assistant.dart';

final assistantRepositoryProvider = Provider<AssistantRepository>(
  (ref) => AssistantRepository(ref.watch(apiClientProvider)),
);

/// Whether this server has the assistant switched on; false when it cannot be asked (older
/// server, offline), so the entry points stay hidden rather than failing on tap.
final assistantStatusProvider = FutureProvider<AssistantStatus>((ref) async {
  ref.watch(sessionProvider);
  try {
    return await ref.watch(assistantRepositoryProvider).status();
  } on ApiFailure {
    return const AssistantStatus(enabled: false);
  }
});

class AssistantState {
  const AssistantState({this.entries = const [], this.conversationId, this.busy = false, this.remainingToday});

  final List<ChatEntry> entries;
  final String? conversationId;
  final bool busy;
  final int? remainingToday;

  AssistantState copyWith({List<ChatEntry>? entries, String? conversationId, bool? busy, int? remainingToday}) =>
      AssistantState(
        entries: entries ?? this.entries,
        conversationId: conversationId ?? this.conversationId,
        busy: busy ?? this.busy,
        remainingToday: remainingToday ?? this.remainingToday,
      );
}

/// The conversation on screen. It survives closing the chat (the till may open after a sale card)
/// and ends at sign-out or «محادثة جديدة».
class AssistantController extends Notifier<AssistantState> {
  /// Cards that ended since the last message: the assistant hears about them with the next one.
  final List<Map<String, Object?>> _events = [];

  @override
  AssistantState build() {
    ref.watch(sessionProvider);
    _events.clear();
    return const AssistantState();
  }

  /// The reply text, or null when the message could not be sent (an error entry shows instead).
  Future<String?> send(String text) async {
    final message = text.trim();
    if (message.isEmpty || state.busy) return null;
    final entries = [...state.entries.where((e) => e is! ErrorEntry), UserEntry(message)];
    state = state.copyWith(entries: entries, busy: true);
    final events = List<Map<String, Object?>>.of(_events);
    try {
      final reply = await ref
          .read(assistantRepositoryProvider)
          .send(message, conversationId: state.conversationId, events: events);
      _events.removeRange(0, events.length.clamp(0, _events.length));
      state = state.copyWith(
        entries: [...state.entries, AssistantEntry(reply.reply, actions: reply.actions)],
        conversationId: reply.conversationId,
        busy: false,
        remainingToday: reply.remainingToday,
      );
      return reply.reply;
    } on ApiFailure catch (failure) {
      state = state.copyWith(
        entries: [...state.entries, ErrorEntry(failure.message ?? '', retryMessage: message)],
        busy: false,
      );
      return null;
    }
  }

  /// «إعادة المحاولة»: the failed message is sent again (its first copy is dropped from the list).
  Future<String?> retry(ErrorEntry entry) {
    final entries = [...state.entries]..remove(entry);
    if (entries.isNotEmpty && entries.last is UserEntry && (entries.last as UserEntry).text == entry.retryMessage) {
      entries.removeLast();
    }
    state = state.copyWith(entries: entries);
    return send(entry.retryMessage);
  }

  /// A card changed: shown at once, and remembered for the assistant once it has ended.
  void update(AssistantAction action) {
    state = state.copyWith(
      entries: [
        for (final e in state.entries)
          if (e is AssistantEntry && e.actions.any((a) => a.id == action.id)) e.withAction(action) else e,
      ],
    );
    final event = action.toEvent();
    if (event != null) _events.add(event);
  }

  /// Starts over: the server forgets the conversation too.
  Future<void> reset() async {
    final id = state.conversationId;
    _events.clear();
    state = const AssistantState();
    if (id != null) {
      try {
        await ref.read(assistantRepositoryProvider).forget(id);
      } on ApiFailure {
        // It expires on its own after two hours.
      }
    }
  }
}

final assistantControllerProvider = NotifierProvider<AssistantController, AssistantState>(AssistantController.new);
