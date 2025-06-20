import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../api/posts_service.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/feed_cubit.dart';
import '../theme/app_theme.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';
import 'blackhat_feed_screen.dart';
import 'chat_list_screen.dart';
import 'notifications_screen.dart';
import 'activity_log_screen.dart';
import 'user_search_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({Key? key}) : super(key: key);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  final List<Widget?> _screens = List.filled(7, null); // Initialize with null

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        int? userId;
        if (state is AuthAuthenticated) {
          userId = state.user.userId;
        }
        // If not authenticated, show loading or error (should not happen)
        if (userId == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              _getScreen(
                  0,
                  () => BlocProvider(
                        create: (_) =>
                            FeedCubit(PostsService(), userId!)..fetchFeed(),
                        child: FeedScreen(userId: userId!),
                      )),
              _getScreen(1, () => BlackHatFeedScreen(userId: userId!)),
              _getScreen(2, () => ChatListScreen(userId: userId!)),
              _getScreen(3, () => NotificationsScreen(userId: userId!)),
              _getScreen(4, () => ActivityLogScreen(userId: userId!)),
              _getScreen(5, () => UserSearchScreen(userId: userId!)),
              _getScreen(6, () => ProfileScreen(userId: userId!)),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: AppTheme.surfaceColor,
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Feed'),
              BottomNavigationBarItem(icon: Icon(Icons.visibility), label: 'BlackHat'),
              BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Messages'),
              BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
              BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Activity'),
              BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }

  Widget _getScreen(int index, Widget Function() screenBuilder) {
    // Lazy load screens - only create when first accessed
    if (_screens[index] == null) {
      _screens[index] = screenBuilder();
    }
    return _screens[index]!;
  }
} 