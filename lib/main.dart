import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/app_messenger.dart';
import 'core/router/app_router.dart';
import 'core/storage/app_preferences.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_controller.dart';
import 'features/consumptions/presentation/anonymous_order_dialog.dart';
import 'features/consumptions/presentation/consumption_records_dialog.dart';
import 'features/consumptions/presentation/quick_deduct_dialog.dart';
import 'features/consumptions/providers/consumption_entries.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        quickDeductEntryProvider.overrideWith(
          (ref) =>
              (context, patient) =>
                  showQuickDeductDialog(context, patient: patient),
        ),
        anonymousOrderEntryProvider.overrideWith(
          (ref) => (context) => showAnonymousOrderDialog(context),
        ),
        consumptionRecordsEntryProvider.overrideWith(
          (ref) => (context) => showConsumptionRecordsDialog(context),
        ),
      ],
      child: const RhisPadApp(),
    ),
  );
}

class RhisPadApp extends ConsumerWidget {
  const RhisPadApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authUnauthorizedListenerProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'RHIS 康复工作台',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: appScaffoldMessengerKey,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
