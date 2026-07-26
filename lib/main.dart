// MeshTalk — App entry point
// Initialises Sentry, ProviderScope, GoRouter.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SentryFlutter.init(
    (options) {
      options.dsn = AppConstants.sentryDsn;
      options.tracesSampleRate = 1.0;
      options.environment = AppConstants.environment;
    },
    appRunner: () => runApp(
      const ProviderScope(
        child: MeshTalkApp(),
      ),
    ),
  );
}
