import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../more/presentation/more_widgets.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../application/action_runner.dart';
import '../application/assistant_controller.dart';
import '../application/voice.dart';
import '../domain/assistant.dart';
import '../domain/voice_commands.dart';
import 'assistant_consent.dart';
import 'haseeb_mascot.dart';

/// The only way into the assistant: the first time, the user is asked whether their questions and
/// the shop data a reply needs may go to Google Gemini ([ensureAssistantConsent]); without a yes the
/// chat does not open and nothing is sent.
Future<void> openAssistant(BuildContext context) async {
  if (!await ensureAssistantConsent(context) || !context.mounted) return;
  await Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => const AssistantScreen()));
}

/// The smart assistant: ask by typing or speaking; anything that would change the shop comes back
/// as a card that does nothing until «تأكيد» (tapped, typed or said).
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _listening = false;
  bool _speak = false;

  /// Voice conversation: every reply is said aloud, then the mic opens again by itself. It ends
  /// on «وقف», on silence, on the stop button, or when a card opens another screen.
  bool _handsFree = false;

  // Kept here: dispose may not read providers.
  late final AssistantVoice _voice;

  /// «حسيب»: he talks while a reply is said aloud (or briefly when it lands, and to greet), and
  /// gets bored after half a minute with nothing going on.
  bool _speaking = false;
  bool _greeting = false;
  bool _bored = false;
  Timer? _greetTimer;
  Timer? _boredTimer;
  static const _boredAfter = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _voice = ref.read(assistantVoiceProvider);
    _voice.speakReplies().then((on) {
      if (mounted) setState(() => _speak = on);
    });
    // A short hello when the chat opens.
    _greeting = true;
    _greetTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _greeting = false);
    });
    _poke();
  }

  @override
  void dispose() {
    _greetTimer?.cancel();
    _boredTimer?.cancel();
    _handsFree = false;
    _voice.stop();
    _voice.quiet();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _voiceOut => _speak || _handsFree;

  HaseebMood _mood(bool busy) {
    if (busy) return HaseebMood.thinking;
    if (_speaking || _greeting) return HaseebMood.talking;
    if (_bored && !_listening && !_handsFree) return HaseebMood.bored;
    return HaseebMood.idle;
  }

  /// Something happened: he is not bored, and the half minute starts again.
  void _poke() {
    _boredTimer?.cancel();
    if (_bored && mounted) setState(() => _bored = false);
    _boredTimer = Timer(_boredAfter, () {
      if (mounted) setState(() => _bored = true);
    });
  }

  void _talkFor(Duration time) {
    _greetTimer?.cancel();
    if (mounted) setState(() => _greeting = true);
    _greetTimer = Timer(time, () {
      if (mounted) setState(() => _greeting = false);
    });
  }

  /// Says [text] aloud, with «حسيب» talking until it ends.
  Future<void> _say(String text) async {
    if (mounted) setState(() => _speaking = true);
    try {
      await _voice.speak(text);
    } finally {
      if (mounted) setState(() => _speaking = false);
      _poke();
    }
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) {
      _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  });

  /// Takes back the yes to Google Gemini: the chat ends and closes, and the next opening asks again.
  Future<void> _withdrawConsent() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    final done = AppLocalizations.of(context).asConsentWithdrawn;
    _handsFree = false;
    await _voice.stop();
    await withdrawAssistantConsent(ref);
    await ref.read(assistantControllerProvider.notifier).reset();
    messenger?.showSnackBar(SnackBar(content: Text(done)));
    if (mounted) unawaited(navigator.maybePop());
  }

  Future<void> _send([String? text]) async {
    final message = (text ?? _input.text).trim();
    if (message.isEmpty) return;
    _input.clear();
    _poke();
    setState(() {});
    final command = parseVoiceCommand(message);
    if (command != null && await _answerCard(command)) return;
    // Nothing goes to Gemini without the user's yes, however the screen was opened (5.1.2(i)).
    if (!await hasAssistantConsent(ref)) {
      if (!mounted || !await ensureAssistantConsent(context) || !mounted) return;
    }
    _toBottom();
    final reply = await ref.read(assistantControllerProvider.notifier).send(message);
    _toBottom();
    if (!mounted) return;
    if (reply == null) {
      // The error shows with «إعادة المحاولة»; the conversation waits for a hand.
      if (_handsFree) _endHandsFree();
      return;
    }
    _poke();
    if (_voiceOut) {
      await _say(reply);
    } else {
      _talkFor(const Duration(milliseconds: 1600));
    }
    _listenAgain();
  }

  /// The cards of the last reply still waiting, when nothing was said after it.
  List<AssistantAction> _waitingCards() {
    final entries = ref.read(assistantControllerProvider).entries;
    final last = entries.lastOrNull;
    if (last is! AssistantEntry) return const [];
    return [for (final a in last.actions) if (a.open && a.type != AssistantActionType.unknown) a];
  }

  /// «أكّد» / «إلغاء» / «وقف» are answered here, not sent to the assistant. False when there is
  /// nothing for them to answer: the words then go to the assistant like any message.
  Future<bool> _answerCard(VoiceCommand command) async {
    if (command.kind == VoiceCommandKind.stop) {
      if (!_handsFree) return false;
      _endHandsFree();
      return true;
    }
    final waiting = _waitingCards();
    if (waiting.isEmpty) return false;
    final targets = command.all ? waiting : [waiting.first];
    if (command.kind == VoiceCommandKind.cancel) {
      for (final action in targets) {
        _cancel(action);
      }
      await _feedback(const RunCancelled());
      _listenAgain();
      return true;
    }
    for (final action in targets) {
      if (!mounted) return true;
      final opens = action.type.opensScreen;
      final result = await _confirm(action);
      // Another screen took over (or the chat closed): nothing more is said or heard here.
      if (opens || !mounted) return true;
      await _feedback(result);
    }
    _listenAgain();
    return true;
  }

  /// What became of a card, said aloud when the replies are spoken.
  Future<void> _feedback(RunResult result) async {
    if (!mounted || !_voiceOut) return;
    final t = AppLocalizations.of(context);
    await _say(switch (result) {
      RunDone(:final detail) => t.asVoiceDone(detail),
      RunCancelled() => t.asVoiceCancelled,
      RunFailed(:final reason) => t.asVoiceFailed(reason),
    });
  }

  void _listenAgain() {
    if (_handsFree && mounted && !_listening && !ref.read(assistantControllerProvider).busy) _startListening();
  }

  Future<void> _startListening() async {
    final t = AppLocalizations.of(context);
    final problem = await _voice.listen(
      onWords: (words) {
        if (mounted) setState(() => _input.text = words);
      },
      onDone: (words) {
        if (!mounted) return;
        setState(() => _listening = false);
        if (words.trim().isNotEmpty) {
          _send(words);
        } else if (_handsFree) {
          _endHandsFree();
        }
      },
      onSilence: () {
        if (!mounted) return;
        setState(() => _listening = false);
        // Nobody spoke: the conversation ends rather than keep the mic open.
        if (_handsFree) _endHandsFree();
      },
    );
    if (!mounted) return;
    if (problem != null) {
      setState(() => _handsFree = false);
      showNote(context, problem == VoiceProblem.denied ? t.asMicDenied : t.asNoSpeech);
      return;
    }
    setState(() => _listening = true);
  }

  Future<void> _mic() async {
    _poke();
    if (_listening) {
      await _voice.stop();
      if (!mounted) return;
      setState(() => _listening = false);
      if (_handsFree) _endHandsFree();
      return;
    }
    await _startListening();
  }

  Future<void> _toggleHandsFree() async {
    if (_handsFree) return _endHandsFree();
    setState(() => _handsFree = true);
    await _voice.quiet();
    if (!mounted) return;
    if (!ref.read(assistantControllerProvider).busy && !_listening) await _startListening();
  }

  void _endHandsFree({bool note = true}) {
    if (!mounted) return;
    final wasOn = _handsFree;
    setState(() {
      _handsFree = false;
      _listening = false;
    });
    _voice.stop();
    _voice.quiet();
    if (note && wasOn) showNote(context, AppLocalizations.of(context).asHandsFreeEnded);
  }

  Future<void> _toggleSpeak() async {
    final on = !_speak;
    await _voice.setSpeakReplies(on);
    if (!mounted) return;
    setState(() => _speak = on);
    final t = AppLocalizations.of(context);
    showNote(context, on ? t.asSpeakOn : t.asSpeakOff);
  }

  Future<RunResult> _confirm(AssistantAction action) async {
    // A card that opens a screen ends the voice conversation: that screen is worked by hand.
    if (action.type.opensScreen) _endHandsFree(note: false);
    final controller = ref.read(assistantControllerProvider.notifier);
    controller.update(action.withStatus(ActionStatus.running));
    final result = await AssistantActionRunner(ref).run(context, action);
    switch (result) {
      case RunDone(:final detail, :final leaveChat):
        controller.update(action.withStatus(ActionStatus.done, detail: detail));
        if (leaveChat && mounted) {
          showNote(context, detail);
          Navigator.of(context).pop();
        }
      case RunCancelled():
        controller.update(action.withStatus(ActionStatus.cancelled));
      case RunFailed(:final reason):
        controller.update(action.withStatus(ActionStatus.failed, detail: reason));
    }
    return result;
  }

  /// «تأكيد» tapped: in a voice conversation the result is said and the mic opens again.
  Future<void> _confirmTapped(AssistantAction action) async {
    final opens = action.type.opensScreen;
    await _voice.stop();
    if (mounted) setState(() => _listening = false);
    final result = await _confirm(action);
    if (opens || !mounted) return;
    await _feedback(result);
    _listenAgain();
  }

  void _cancel(AssistantAction action) =>
      ref.read(assistantControllerProvider.notifier).update(action.withStatus(ActionStatus.cancelled));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final state = ref.watch(assistantControllerProvider);
    final business = ref.watch(businessTypeProvider);
    final remaining = state.remainingToday;
    final mood = _mood(state.busy);

    return Scaffold(
      backgroundColor: HisbahColors.ground,
      appBar: AppBar(
        // The welcome shows «حسيب» large; in a conversation he sits by the title.
        title: state.entries.isEmpty
            ? Text(t.asTitle)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HaseebMascot(key: const Key('assistant.haseebBar'), mood: mood, size: 36),
                  const SizedBox(width: 8),
                  Flexible(child: Text(t.asTitle, overflow: TextOverflow.ellipsis)),
                ],
              ),
        actions: [
          IconButton(
            key: const Key('assistant.handsFree'),
            tooltip: t.asHandsFree,
            isSelected: _handsFree,
            onPressed: _toggleHandsFree,
            icon: const Icon(Icons.record_voice_over_outlined),
            selectedIcon: const Icon(Icons.record_voice_over_rounded),
          ),
          IconButton(
            key: const Key('assistant.speak'),
            tooltip: _speak ? t.asSpeakOn : t.asSpeakOff,
            onPressed: _toggleSpeak,
            icon: Icon(_speak ? Icons.volume_up_rounded : Icons.volume_off_outlined),
          ),
          if (state.entries.isNotEmpty)
            IconButton(
              key: const Key('assistant.reset'),
              tooltip: t.asNewChat,
              onPressed: state.busy ? null : () => ref.read(assistantControllerProvider.notifier).reset(),
              icon: const Icon(Icons.add_comment_outlined),
            ),
          PopupMenuButton<void>(
            key: const Key('assistant.menu'),
            itemBuilder: (_) => [
              PopupMenuItem<void>(
                key: const Key('assistant.withdrawConsent'),
                onTap: _withdrawConsent,
                child: Text(t.asConsentWithdraw),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: state.entries.isEmpty
                  ? _Welcome(
                      mood: mood,
                      suggestions: [
                        t.asSuggestLow,
                        t.asSuggestToday,
                        t.asSuggestDebts,
                        if (business.tracksExpiry) t.asSuggestExpiring,
                      ],
                      onPick: _send,
                    )
                  : ListView.builder(
                      key: const Key('assistant.list'),
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      itemCount: state.entries.length + (state.busy ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (i == state.entries.length) return const _Thinking();
                        return switch (state.entries[i]) {
                          UserEntry(:final text) => _UserBubble(text: text),
                          AssistantEntry(:final text, :final actions) => _AssistantBlock(
                            text: text,
                            actions: actions,
                            onConfirm: _confirmTapped,
                            onCancel: _cancel,
                          ),
                          final ErrorEntry e => _ErrorBlock(
                            entry: e,
                            onRetry: state.busy ? null : () => ref.read(assistantControllerProvider.notifier).retry(e),
                          ),
                        };
                      },
                    ),
            ),
            if (remaining != null && remaining <= 10)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(t.asRemaining(remaining), style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted)),
              ),
            if (_handsFree) _HandsFreeStrip(onStop: _endHandsFree),
            _Composer(
              controller: _input,
              listening: _listening,
              busy: state.busy,
              onSend: () => _send(),
              onMic: _mic,
              onChanged: () {
                _poke();
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Over the composer while the voice conversation runs: what to say, and the way out.
class _HandsFreeStrip extends StatelessWidget {
  const _HandsFreeStrip({required this.onStop});

  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      key: const Key('assistant.handsFreeStrip'),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
      decoration: const BoxDecoration(
        color: HisbahColors.primaryTint,
        border: Border(top: BorderSide(color: HisbahColors.primaryOutline)),
      ),
      child: Row(
        children: [
          const Icon(Icons.graphic_eq_rounded, size: 20, color: HisbahColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(t.asHandsFreeOn, style: const TextStyle(fontSize: 13.5, height: 1.5, color: HisbahColors.ink)),
          ),
          TextButton(key: const Key('assistant.handsFreeStop'), onPressed: onStop, child: Text(t.asHandsFreeStop)),
        ],
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.mood, required this.suggestions, required this.onPick});

  final HaseebMood mood;
  final List<String> suggestions;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      children: [
        Center(child: HaseebMascot(key: const Key('assistant.haseeb'), mood: mood, size: 112)),
        const SizedBox(height: 12),
        Text(t.asWelcome, style: const TextStyle(fontSize: 16, height: 1.7, color: HisbahColors.ink)),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in suggestions)
              ActionChip(
                label: Text(s),
                onPressed: () => onPick(s),
                backgroundColor: HisbahColors.raised,
                side: const BorderSide(color: HisbahColors.primaryOutline),
                labelStyle: const TextStyle(fontFamily: AppTheme.fontFamily, color: HisbahColors.primary, fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ],
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Container(
      margin: const EdgeInsets.only(top: 8, bottom: 8, left: 8, right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
      decoration: const BoxDecoration(
        color: HisbahColors.primaryTint,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(HisbahRadius.card),
          topEnd: Radius.circular(HisbahRadius.card),
          bottomStart: Radius.circular(HisbahRadius.card),
          bottomEnd: Radius.circular(4),
        ),
      ),
      child: Text(text, style: const TextStyle(fontSize: 15, color: HisbahColors.ink)),
    ),
  );
}

/// The assistant writes on the page itself (no bubble), like a note in the shop's notebook; its
/// cards sit under the words.
class _AssistantBlock extends StatelessWidget {
  const _AssistantBlock({required this.text, required this.actions, required this.onConfirm, required this.onCancel});

  final String text;
  final List<AssistantAction> actions;
  final ValueChanged<AssistantAction> onConfirm;
  final ValueChanged<AssistantAction> onCancel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (text.trim().isNotEmpty)
          SelectableText(text, style: const TextStyle(fontSize: 15.5, height: 1.65, color: HisbahColors.ink)),
        for (final action in actions) ...[
          const SizedBox(height: 10),
          ActionCard(action: action, onConfirm: () => onConfirm(action), onCancel: () => onCancel(action)),
        ],
      ],
    ),
  );
}

/// A proposed change, set like a receipt slip: what will happen, then «تأكيد» or «إلغاء».
class ActionCard extends StatelessWidget {
  const ActionCard({super.key, required this.action, required this.onConfirm, required this.onCancel});

  final AssistantAction action;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final settled = !action.open && action.status != ActionStatus.running;
    return Container(
      key: Key('assistant.card.${action.id}'),
      decoration: BoxDecoration(
        color: HisbahColors.raised,
        borderRadius: BorderRadius.circular(HisbahRadius.field),
        border: Border.all(color: HisbahColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: settled ? HisbahColors.border : HisbahColors.primary),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(_icon(action.type), size: 20, color: HisbahColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(action.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final line in action.lines)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(line, style: const TextStyle(fontSize: 14, color: HisbahColors.ink)),
                      ),
                    const SizedBox(height: 10),
                    _footer(t),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footer(AppLocalizations t) => switch (action.status) {
    ActionStatus.waiting => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton(
                key: Key('assistant.confirm.${action.id}'),
                onPressed: action.type == AssistantActionType.unknown ? null : onConfirm,
                child: Text(t.asConfirm),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(key: Key('assistant.cancel.${action.id}'), onPressed: onCancel, child: Text(t.asCancel)),
          ],
        ),
        const SizedBox(height: 6),
        Text(t.asSayConfirm, style: const TextStyle(fontSize: 12.5, color: HisbahColors.inkMuted)),
      ],
    ),
    ActionStatus.running => const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: LinearProgressIndicator(minHeight: 3),
    ),
    ActionStatus.done => _Stamp(tone: StatusTone.success, icon: Icons.check_rounded, label: t.asDone),
    ActionStatus.cancelled => _Stamp(tone: StatusTone.neutral, icon: Icons.close_rounded, label: t.asCancelled),
    ActionStatus.failed => _Stamp(
      tone: StatusTone.error,
      icon: Icons.error_outline_rounded,
      label: t.asFailed(action.detail ?? ''),
    ),
  };

  static IconData _icon(AssistantActionType type) => switch (type) {
    AssistantActionType.sale => Icons.point_of_sale_outlined,
    AssistantActionType.updateProduct => Icons.edit_outlined,
    AssistantActionType.adjustStock => Icons.inventory_outlined,
    AssistantActionType.addProduct => Icons.add_box_outlined,
    AssistantActionType.addCustomer => Icons.person_add_alt_outlined,
    AssistantActionType.addDebt => Icons.menu_book_outlined,
    AssistantActionType.recordPayment => Icons.payments_outlined,
    AssistantActionType.addBatch => Icons.event_outlined,
    AssistantActionType.addVariants => Icons.checkroom_outlined,
    AssistantActionType.goodsReceipt => Icons.local_shipping_outlined,
    AssistantActionType.unknown => Icons.help_outline_rounded,
  };
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.tone, required this.icon, required this.label});

  final StatusTone tone;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(HisbahRadius.chip)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: tone.fg),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: TextStyle(color: tone.fg, fontWeight: FontWeight.w700))),
        ],
      ),
    ),
  );
}

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        const SizedBox(width: 10),
        Text(AppLocalizations.of(context).asThinking, style: const TextStyle(color: HisbahColors.inkMuted)),
      ],
    ),
  );
}

class _ErrorBlock extends StatelessWidget {
  const _ErrorBlock({required this.entry, required this.onRetry});

  final ErrorEntry entry;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ToneCard(
        tone: StatusTone.error,
        icon: Icons.error_outline_rounded,
        title: entry.text.isEmpty ? t.formNetwork : entry.text,
        alert: true,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: onRetry, child: Text(t.retry)),
          ),
        ],
      ),
    );
  }
}

/// The text field, and the one large control: the round mic, which fills while it listens.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.listening,
    required this.busy,
    required this.onSend,
    required this.onMic,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool listening;
  final bool busy;
  final VoidCallback onSend;
  final VoidCallback onMic;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final hasText = controller.text.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: const BoxDecoration(
        color: HisbahColors.surface,
        border: Border(top: BorderSide(color: HisbahColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              key: const Key('assistant.input'),
              controller: controller,
              enabled: !busy,
              minLines: 1,
              maxLines: 4,
              maxLength: 1000,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              onChanged: (_) => onChanged(),
              decoration: InputDecoration(
                hintText: listening ? t.asListening : t.asHint,
                counterText: '',
                filled: true,
                fillColor: HisbahColors.raised,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (hasText && !listening)
            Semantics(
              label: t.asSendA11y,
              button: true,
              child: IconButton.filled(
                key: const Key('assistant.send'),
                tooltip: t.asSend,
                onPressed: busy ? null : onSend,
                iconSize: 24,
                style: IconButton.styleFrom(minimumSize: const Size(56, 56), backgroundColor: HisbahColors.primary),
                icon: const Icon(Icons.send_rounded, textDirection: TextDirection.rtl),
              ),
            )
          else
            _MicButton(listening: listening, onTap: busy ? null : onMic),
        ],
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({required this.listening, required this.onTap});

  final bool listening;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: listening ? t.asStopMic : t.asMicA11y,
      button: true,
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: listening ? HisbahColors.primary : HisbahColors.raised,
          border: Border.all(color: HisbahColors.primary, width: 2),
          boxShadow: listening && !reduce
              ? const [BoxShadow(color: HisbahColors.primaryOutline, blurRadius: 0, spreadRadius: 6)]
              : const [],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const Key('assistant.mic'),
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(
              listening ? Icons.stop_rounded : Icons.mic_none_rounded,
              size: 28,
              color: listening ? HisbahColors.onPrimary : HisbahColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Home: one quiet line that opens the assistant (only when the server has it on).
class AssistantHomeCard extends ConsumerWidget {
  const AssistantHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(assistantStatusProvider).value?.enabled ?? false;
    if (!enabled) return const SizedBox.shrink();
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: HisbahColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisbahRadius.button),
          side: const BorderSide(color: HisbahColors.primaryOutline),
        ),
        child: InkWell(
          key: const Key('home.assistant'),
          borderRadius: BorderRadius.circular(HisbahRadius.button),
          onTap: () => openAssistant(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.forum_outlined, color: HisbahColors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(t.asHint, style: const TextStyle(fontSize: 15, color: HisbahColors.inkMuted))),
                const Icon(Icons.mic_none_rounded, color: HisbahColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
