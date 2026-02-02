import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/theme_selector.dart';
import '../../../app/app.dart';
import 'settings_storage.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _loading = true;
  bool _notifications = true;
  bool _sound = true;
  AppLocale _locale = AppLocale.zh;
  AppTheme _appTheme = AppTheme.lightBlue;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final storage = SettingsStorage();
    final data = await storage.load();
    setState(() {
      _notifications = data.notificationsEnabled;
      _sound = data.soundEnabled;
      _locale = data.languageCode == 'en' ? AppLocale.en : AppLocale.zh;
      _appTheme = AppTheme.values[data.themeIndex] ?? AppTheme.lightBlue;
      _loading = false;
    });
  }

  Future<void> _save() async {
    final storage = SettingsStorage();
    await storage.save(
      notificationsEnabled: _notifications,
      soundEnabled: _sound,
      languageCode: _locale == AppLocale.en ? 'en' : 'zh',
      themeIndex: _appTheme.index,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final currentTheme = ref.watch(appThemeProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(strings.t('settings')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionHeader(strings.t('general')),
                const SizedBox(height: 8),
                _buildSwitchTile(
                  icon: Icons.notifications_outlined,
                  title: strings.t('notifications'),
                  value: _notifications,
                  onChanged: (val) {
                    setState(() => _notifications = val);
                    _save();
                  },
                ),
                _buildSwitchTile(
                  icon: Icons.volume_up_outlined,
                  title: strings.t('message_sound'),
                  value: _sound,
                  onChanged: (val) {
                    setState(() => _sound = val);
                    _save();
                  },
                ),
                const SizedBox(height: 24),
                _buildSectionHeader(strings.t('appearance')),
                const SizedBox(height: 8),
                _buildDropdownTile(
                  icon: Icons.language_outlined,
                  title: strings.t('language'),
                  value: _locale,
                  items: [
                    DropdownMenuItem(
                      value: AppLocale.zh,
                      child: Text(strings.t('chinese')),
                    ),
                    DropdownMenuItem(
                      value: AppLocale.en,
                      child: Text(strings.t('english')),
                    ),
                  ],
                  onChanged: (val) async {
                    if (val == null) return;
                    setState(() => _locale = val);
                    await ref.read(localeControllerProvider.notifier).setLocale(val);
                    _save();
                  },
                ),
                _buildThemeSelector(strings, currentTheme),
                const SizedBox(height: 24),
                _buildSectionHeader(strings.t('data')),
                const SizedBox(height: 8),
                _buildTile(
                  icon: Icons.delete_outline,
                  title: strings.t('clear_cache'),
                  onTap: () async {
                    await SettingsStorage().clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(strings.t('cache_cleared'))));
                    }
                  },
                ),
                _buildTile(
                  icon: Icons.key_off_outlined,
                  title: strings.t('clear_tokens'),
                  onTap: () async {
                    await ref.read(tokenStorageProvider).clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(strings.t('tokens_cleared'))));
                    }
                  },
                ),
                const SizedBox(height: 24),
                _buildSectionHeader(strings.t('about')),
                const SizedBox(height: 8),
                _buildTile(
                  icon: Icons.info_outline,
                  title: strings.t('version'),
                  trailing: const Text('0.1.0'),
                  onTap: null,
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[600]),
        title: Text(title),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: primaryColor,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildDropdownTile({
    required IconData icon,
    required String title,
    required dynamic value,
    required List<DropdownMenuItem> items,
    required ValueChanged<dynamic> onChanged,
  }) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[600]),
        title: Text(title),
        trailing: DropdownButton(
          value: value,
          items: items,
          onChanged: onChanged,
          underline: const SizedBox.shrink(),
          iconEnabledColor: primaryColor,
          dropdownColor: Colors.white,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required VoidCallback? onTap,
    Widget? trailing,
  }) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[600]),
        title: Text(title),
        trailing: trailing,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildThemeSelector(dynamic strings, AppTheme currentTheme) {
    String themeName;
    switch (currentTheme) {
      case AppTheme.lightBlue:
        themeName = strings.t('theme_light_blue');
        break;
      case AppTheme.cartoon:
        themeName = strings.t('theme_cartoon');
        break;
      case AppTheme.dark:
        themeName = strings.t('theme_dark');
        break;
      case AppTheme.pink:
        themeName = strings.t('theme_pink');
        break;
      case AppTheme.green:
        themeName = strings.t('theme_green');
        break;
      case AppTheme.purple:
        themeName = strings.t('theme_purple');
        break;
      default:
        themeName = strings.t('theme_light_blue');
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: ListTile(
        leading: const Icon(Icons.palette_outlined, color: Colors.grey),
        title: Text(strings.t('theme')),
        subtitle: Text(themeName),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => Container(
              height: 400,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.t('select_theme'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ThemeSelector(
                      onThemeSelected: () {
                        _save();
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}