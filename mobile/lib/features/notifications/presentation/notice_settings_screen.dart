import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/domain/app_user.dart';
import '../../sale/presentation/sale_widgets.dart' show LineCard;
import '../domain/notice_prefs.dart';

/// This phone's notification choices, saved where the background check reads them.
class NoticePrefsController extends Notifier<NoticePrefs> {
  @override
  NoticePrefs build() {
    unawaited(_restore());
    return const NoticePrefs();
  }

  bool _changed = false;

  Future<void> _restore() async {
    final saved = NoticePrefs.decode(await ref.read(keyValueStoreProvider).read(NoticePrefs.storageKey));
    if (ref.mounted && !_changed) state = saved;
  }

  void _set(NoticePrefs next) {
    _changed = true;
    state = next;
    unawaited(ref.read(keyValueStoreProvider).write(NoticePrefs.storageKey, next.encode()));
  }

  void toggle(NoticeKind kind, bool on) => _set(state.toggled(kind, on));

  void setMorning(int minutes) => _set(state.copyWith(morningMinutes: minutes));

  void setEvening(int minutes) => _set(state.copyWith(eveningMinutes: minutes));
}

final noticePrefsProvider = NotifierProvider<NoticePrefsController, NoticePrefs>(NoticePrefsController.new);

/// «إعدادات الإشعارات»: each kind on or off, and the morning and evening times. Staff see only the
/// kinds that reach them (no money).
class NoticeSettingsScreen extends ConsumerWidget {
  const NoticeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final prefs = ref.watch(noticePrefsProvider);
    final controller = ref.read(noticePrefsProvider.notifier);
    final session = ref.watch(sessionProvider);
    final withMoney = session is SignedIn && session.user.role != UserRole.employee;

    List<Widget> kinds(NoticeSlot slot) => [
      for (final kind in NoticeKind.values)
        if (kind.slot == slot && (withMoney || !kind.money))
          SwitchListTile(
            key: Key('notices.${kind.name}'),
            value: prefs.isOn(kind),
            onChanged: (on) => controller.toggle(kind, on),
            title: Text(_title(t, kind), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            subtitle: Text(_sub(t, kind), style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
          ),
    ];

    Widget section(String title, List<Widget> rows) => rows.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ),
                LineCard(
                  // The switches' ink is painted on the card itself.
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      children: [
                        for (var i = 0; i < rows.length; i++) ...[if (i > 0) const Divider(height: 1), rows[i]],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );

    final morning = kinds(NoticeSlot.morning);
    final evening = kinds(NoticeSlot.evening);
    return Scaffold(
      appBar: AppBar(title: Text(t.noticeSettingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            section(t.noticeSettingsMorning, [
              if (morning.isNotEmpty)
                _TimeRow(
                  key: const Key('notices.morningTime'),
                  minutes: prefs.morningMinutes,
                  onPicked: controller.setMorning,
                ),
              ...morning,
            ]),
            section(t.noticeSettingsEvening, [
              if (evening.isNotEmpty)
                _TimeRow(
                  key: const Key('notices.eveningTime'),
                  minutes: prefs.eveningMinutes,
                  onPicked: controller.setEvening,
                ),
              ...evening,
            ]),
            section(t.noticeSettingsAnytime, kinds(NoticeSlot.anytime)),
            Text(t.noticeSettingsNote, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
          ],
        ),
      ),
    );
  }

  static String _title(AppLocalizations t, NoticeKind kind) => switch (kind) {
    NoticeKind.morning => t.noticeKindMorning,
    NoticeKind.debtsDue => t.noticeKindDebtsDue,
    NoticeKind.suppliers => t.noticeKindSuppliers,
    NoticeKind.lowStock => t.noticeKindLowStock,
    NoticeKind.subscription => t.noticeKindSubscription,
    NoticeKind.unsynced => t.noticeKindUnsynced,
    NoticeKind.heldCarts => t.noticeKindHeldCarts,
    NoticeKind.evening => t.noticeKindEvening,
  };

  static String _sub(AppLocalizations t, NoticeKind kind) => switch (kind) {
    NoticeKind.morning => t.noticeKindMorningSub,
    NoticeKind.debtsDue => t.noticeKindDebtsDueSub,
    NoticeKind.suppliers => t.noticeKindSuppliersSub,
    NoticeKind.lowStock => t.noticeKindLowStockSub,
    NoticeKind.subscription => t.noticeKindSubscriptionSub,
    NoticeKind.unsynced => t.noticeKindUnsyncedSub,
    NoticeKind.heldCarts => t.noticeKindHeldCartsSub,
    NoticeKind.evening => t.noticeKindEveningSub,
  };
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({super.key, required this.minutes, required this.onPicked});

  final int minutes;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return ListTile(
      leading: const Icon(Icons.schedule_rounded, color: HisbahColors.primary),
      title: Text(t.noticeSettingsTime, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      trailing: Text(
        MaterialLocalizations.of(context).formatTimeOfDay(time),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: HisbahColors.primary),
      ),
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time);
        if (picked != null) onPicked(picked.hour * 60 + picked.minute);
      },
    );
  }
}
