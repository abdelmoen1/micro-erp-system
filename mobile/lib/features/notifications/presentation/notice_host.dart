import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../more/presentation/more_widgets.dart' show pushScreen;
import '../../sync/presentation/sync_screen.dart' show openSyncScreen;
import '../application/notice_service.dart';
import '../domain/notice_prefs.dart';
import 'alerts_screen.dart';

/// Inside the signed-in shell: asks for the notification permission once, runs the notice check
/// when the app opens or comes back (a phone that held back the background check still gets its
/// morning notice), and opens the right screen when a notification is tapped.
class NoticeHost extends ConsumerStatefulWidget {
  const NoticeHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends ConsumerState<NoticeHost> {
  static const _askedKey = 'notices.permission_asked';

  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _check);
    NoticeService.tapped.addListener(_onTap);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _onTap();
      await _askOnce();
      await _check();
    });
  }

  @override
  void dispose() {
    _listener.dispose();
    NoticeService.tapped.removeListener(_onTap);
    super.dispose();
  }

  Future<void> _askOnce() async {
    if (!NoticeService.supported) return;
    final store = ref.read(keyValueStoreProvider);
    if (await store.read(_askedKey) != null) return;
    await store.write(_askedKey, '1');
    await NoticeService.requestPermission();
  }

  Future<void> _check() async {
    if (!NoticeService.supported || !mounted) return;
    try {
      await NoticeService.check(store: ref.read(keyValueStoreProvider), offline: ref.read(offlineStoreProvider));
    } on Object catch (e) {
      debugPrint('Notice check failed: $e');
    }
  }

  void _onTap() {
    final kind = NoticeService.tapped.value;
    if (kind == null || !mounted) return;
    NoticeService.tapped.value = null;
    switch (kind) {
      case NoticeKind.heldCarts:
        GoRouter.of(context).go(Routes.pos);
      case NoticeKind.unsynced:
        openSyncScreen(context);
      default:
        unawaited(pushScreen<void>(context, const AlertsScreen()));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
