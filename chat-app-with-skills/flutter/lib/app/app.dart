import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers.dart';
import '../core/theme/app_theme.dart';
import 'push_coordinator.dart';
import 'router.dart';
import 'app_keys.dart';

final appThemeProvider = StateProvider<AppTheme>((ref) => AppTheme.lightBlue);

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(pushCoordinatorProvider).init());
    Future.microtask(() => _loadTheme());
  }

  Future<void> _loadTheme() async {
    final storage = ref.read(settingsStorageProvider);
    final data = await storage.load();
    if (data.themeIndex >= 0 && data.themeIndex < AppTheme.values.length) {
      ref.read(appThemeProvider.notifier).state = AppTheme.values[data.themeIndex];
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final strings = ref.watch(stringsProvider);
    final appTheme = ref.watch(appThemeProvider);
    
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: strings.t('app_title'),
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: appTheme.themeData,
    );
  }
}
