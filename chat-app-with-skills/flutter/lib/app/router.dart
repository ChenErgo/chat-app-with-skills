import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/chat/presentation/conversation_list_page.dart';
import '../features/chat/presentation/chat_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/feed/presentation/feed_page.dart';
import '../features/friend/presentation/friend_page.dart';
import '../features/group/presentation/group_page.dart';
import '../features/group/presentation/group_members_page.dart';
import '../features/group/presentation/group_detail_page.dart';
import '../features/feed/presentation/feed_comments_page.dart';
import '../features/feed/presentation/feed_likes_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/search/presentation/search_page.dart';
import '../core/widgets/main_navigation.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _buildPage(context, state, const LoginPage()),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainNavigation(
            child: child,
            currentPath: state.uri.path,
          );
        },
        routes: [
          GoRoute(
            path: '/conversations',
            pageBuilder: (context, state) => const NoTransitionPage(child: ConversationListPage()),
          ),
          GoRoute(
            path: '/chat/:id',
            pageBuilder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              final gid = state.uri.queryParameters['group'];
              final mid = int.tryParse(state.uri.queryParameters['message'] ?? '');
              final peerId = int.tryParse(state.uri.queryParameters['peerId'] ?? '');
              final peerName = state.uri.queryParameters['peerName'];
              final peerAvatar = int.tryParse(state.uri.queryParameters['peerAvatar'] ?? '');
              return _buildPage(
                  context,
                  state,
                  ChatPage(
                    conversationId: id,
                    groupId: gid,
                    messageId: mid,
                    peerUserId: peerId,
                    peerName: peerName,
                    peerAvatarId: peerAvatar,
                  ));
            },
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(child: ProfilePage()),
          ),
          GoRoute(
            path: '/profile/edit',
            pageBuilder: (context, state) {
              final data = state.extra is Map<String, dynamic> ? state.extra as Map<String, dynamic> : <String, dynamic>{};
              return _buildPage(context, state, ProfileEditPage(data: data));
            },
          ),
          GoRoute(
            path: '/feed',
            pageBuilder: (context, state) => const NoTransitionPage(child: FeedPage()),
          ),
          GoRoute(
            path: '/feed/create',
            pageBuilder: (context, state) => _buildPage(context, state, const FeedCreatePage()),
          ),
          GoRoute(
            path: '/feed/post/:id',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              final extra = state.extra is Map<String, dynamic> ? state.extra as Map<String, dynamic> : null;
              return _buildPage(context, state, FeedDetailPage(postId: id, item: extra));
            },
          ),
          GoRoute(
            path: '/friends',
            pageBuilder: (context, state) => const NoTransitionPage(child: FriendPage()),
          ),
          GoRoute(
            path: '/friends/add',
            pageBuilder: (context, state) => _buildPage(context, state, const FriendAddPage()),
          ),
          GoRoute(
            path: '/friends/scan',
            pageBuilder: (context, state) => _buildPage(context, state, const FriendQrScanPage()),
          ),
          GoRoute(
            path: '/groups',
            pageBuilder: (context, state) => const NoTransitionPage(child: GroupPage()),
          ),
          GoRoute(
            path: '/groups/:id',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              return _buildPage(context, state, GroupDetailPage(groupId: id));
            },
          ),
          GoRoute(
            path: '/groups/:id/members',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              return _buildPage(context, state, GroupMembersPage(groupId: id));
            },
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => _buildPage(context, state, const SettingsPage()),
          ),
          GoRoute(
            path: '/search',
            pageBuilder: (context, state) => _buildPage(context, state, const SearchPage()),
          ),
        ],
      ),
    ],
  );
});

Page<dynamic> _buildPage(BuildContext context, GoRouterState state, Widget child) {
  final platform = Theme.of(context).platform;
  if (platform == TargetPlatform.iOS) {
    return CupertinoPage(key: state.pageKey, child: child);
  }
  return MaterialPage(key: state.pageKey, child: child);
}
