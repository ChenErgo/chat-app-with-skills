import 'package:shared_preferences/shared_preferences.dart';

class SettingsData {
  final bool notificationsEnabled;
  final bool soundEnabled;
  final String languageCode;
  final int themeIndex;
  SettingsData({
    required this.notificationsEnabled,
    required this.soundEnabled,
    required this.languageCode,
    required this.themeIndex,
  });
}

class SettingsStorage {
  static const _kNotifications = 'settings.notifications';
  static const _kSound = 'settings.sound';
  static const _kLanguage = 'settings.language';
  static const _kTheme = 'settings.theme';

  Future<SettingsData> load() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsData(
      notificationsEnabled: prefs.getBool(_kNotifications) ?? true,
      soundEnabled: prefs.getBool(_kSound) ?? true,
      languageCode: prefs.getString(_kLanguage) ?? 'zh',
      themeIndex: prefs.getInt(_kTheme) ?? 0,
    );
  }

  Future<void> save({
    required bool notificationsEnabled,
    required bool soundEnabled,
    String? languageCode,
    required int themeIndex,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotifications, notificationsEnabled);
    await prefs.setBool(_kSound, soundEnabled);
    if (languageCode != null && languageCode.isNotEmpty) {
      await prefs.setString(_kLanguage, languageCode);
    }
    await prefs.setInt(_kTheme, themeIndex);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kNotifications);
    await prefs.remove(_kSound);
    await prefs.remove(_kLanguage);
    await prefs.remove(_kTheme);
  }
}
