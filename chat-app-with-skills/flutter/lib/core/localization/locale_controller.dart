import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/settings/presentation/settings_storage.dart';
import 'app_localizations.dart';

class LocaleController extends StateNotifier<AppLocale> {
  LocaleController(this.ref) : super(AppLocale.zh) {
    _load();
  }

  final Ref ref;

  Future<void> _load() async {
    final data = await SettingsStorage().load();
    state = data.languageCode == 'en' ? AppLocale.en : AppLocale.zh;
  }

  Future<void> setLocale(AppLocale locale) async {
    state = locale;
    final storage = SettingsStorage();
    final current = await storage.load();
    await storage.save(
      notificationsEnabled: current.notificationsEnabled,
      soundEnabled: current.soundEnabled,
      languageCode: locale == AppLocale.en ? 'en' : 'zh',
      themeIndex: current.themeIndex,
    );
  }
}
