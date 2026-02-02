import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/chat/presentation/conversation_list_page.dart';
import '../../features/feed/presentation/feed_page.dart';
import '../../features/friend/presentation/friend_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/group/presentation/group_page.dart';
import '../providers.dart';

class MainNavigation extends ConsumerStatefulWidget {
  final Widget child;
  final String currentPath;

  const MainNavigation({
    super.key,
    required this.child,
    required this.currentPath,
  });

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _updateSelectedIndex();
  }

  @override
  void didUpdateWidget(MainNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPath != widget.currentPath) {
      _updateSelectedIndex();
    }
  }

  void _updateSelectedIndex() {
    final path = widget.currentPath;
    setState(() {
      if (path.startsWith('/conversations') || path.startsWith('/chat')) {
        _selectedIndex = 0;
      } else if (path.startsWith('/feed')) {
        _selectedIndex = 1;
      } else if (path.startsWith('/friends')) {
        _selectedIndex = 2;
      } else if (path.startsWith('/groups')) {
        _selectedIndex = 3;
      } else if (path.startsWith('/profile') || path.startsWith('/settings')) {
        _selectedIndex = 4;
      } else {
        _selectedIndex = 0;
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    final router = GoRouter.of(context);
    switch (index) {
      case 0:
        router.go('/conversations');
        break;
      case 1:
        router.go('/feed');
        break;
      case 2:
        router.go('/friends');
        break;
      case 3:
        router.go('/groups');
        break;
      case 4:
        router.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final primaryColor = Theme.of(context).primaryColor;
    final scaffoldBackgroundColor = Theme.of(context).scaffoldBackgroundColor;
    
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  icon: Icons.chat_bubble_outline,
                  activeIcon: Icons.chat_bubble,
                  label: strings.t('conversations'),
                  index: 0,
                  primaryColor: primaryColor,
                ),
                _buildNavItem(
                  icon: Icons.feed_outlined,
                  activeIcon: Icons.feed,
                  label: strings.t('feed'),
                  index: 1,
                  primaryColor: primaryColor,
                ),
                _buildNavItem(
                  icon: Icons.people_outline,
                  activeIcon: Icons.people,
                  label: strings.t('friends'),
                  index: 2,
                  primaryColor: primaryColor,
                ),
                _buildNavItem(
                  icon: Icons.group_outlined,
                  activeIcon: Icons.group,
                  label: strings.t('groups'),
                  index: 3,
                  primaryColor: primaryColor,
                ),
                _buildNavItem(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: strings.t('profile'),
                  index: 4,
                  primaryColor: primaryColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required Color primaryColor,
  }) {
    final isSelected = _selectedIndex == index;
    
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? primaryColor : Colors.grey[600],
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? primaryColor : Colors.grey[600],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}