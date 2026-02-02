import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers.dart';
import '../localization/app_localizations.dart';
import '../../app/app.dart';

class ThemeSelector extends ConsumerWidget {
  final VoidCallback onThemeSelected;

  const ThemeSelector({
    super.key,
    required this.onThemeSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final currentTheme = ref.watch(appThemeProvider);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: AppTheme.values.length,
      itemBuilder: (context, index) {
        final theme = AppTheme.values[index];
        final isSelected = theme == currentTheme;

        return InkWell(
          onTap: () {
            ref.read(appThemeProvider.notifier).state = theme;
            onThemeSelected();
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: _getThemeColor(theme),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getThemeIcon(theme),
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _themeLabel(theme, strings),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _themeLabel(AppTheme theme, AppStrings strings) {
    switch (theme) {
      case AppTheme.lightBlue:
        return strings.t('theme_light_blue');
      case AppTheme.cartoon:
        return strings.t('theme_cartoon');
      case AppTheme.dark:
        return strings.t('theme_dark');
      case AppTheme.pink:
        return strings.t('theme_pink');
      case AppTheme.green:
        return strings.t('theme_green');
      case AppTheme.purple:
        return strings.t('theme_purple');
    }
  }

  Color _getThemeColor(AppTheme theme) {
    switch (theme) {
      case AppTheme.lightBlue:
        return const Color(0xFF4A90E2);
      case AppTheme.cartoon:
        return const Color(0xFFFF6B9D);
      case AppTheme.dark:
        return const Color(0xFFBB86FC);
      case AppTheme.pink:
        return const Color(0xFFFF69B4);
      case AppTheme.green:
        return const Color(0xFF4CAF50);
      case AppTheme.purple:
        return const Color(0xFF9C27B0);
    }
  }

  IconData _getThemeIcon(AppTheme theme) {
    switch (theme) {
      case AppTheme.lightBlue:
        return Icons.light_mode;
      case AppTheme.cartoon:
        return Icons.emoji_emotions;
      case AppTheme.dark:
        return Icons.dark_mode;
      case AppTheme.pink:
        return Icons.favorite;
      case AppTheme.green:
        return Icons.eco;
      case AppTheme.purple:
        return Icons.auto_awesome;
    }
  }
}
