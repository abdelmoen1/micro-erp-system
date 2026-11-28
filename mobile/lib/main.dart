import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/notifications/application/notice_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Store notices: the plugin and the half-hourly background check. Never delays the first frame.
  unawaited(NoticeService.start());
  runApp(
    // Riverpod 3 retries failing providers by default; session errors must surface instead.
    ProviderScope(retry: (_, _) => null, child: const SmartShopApp()),
  );
}
