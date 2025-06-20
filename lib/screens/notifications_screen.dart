import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../cubit/notification_cubit.dart';
import '../api/notification_service.dart';
import '../models/notification_dto.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  final int userId;
  const NotificationsScreen({Key? key, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationCubit(NotificationService())..fetchNotifications(userId),
      child: Scaffold(
        backgroundColor: const Color(0xFF262424),
        appBar: AppBar(
          title: SvgPicture.asset(
            'assets/second_logo.svg',
            height: 30,
          ),
          backgroundColor: AppTheme.surfaceColor,
          iconTheme: const IconThemeData(color: Color(0xFFFF0000)),
          actions: [
            IconButton(
              icon: const Icon(Icons.done_all, color: Color(0xFFFF0000)),
              tooltip: 'Mark all as read',
              onPressed: () => context.read<NotificationCubit>().markAllAsRead(userId),
            ),
          ],
        ),
        body: BlocBuilder<NotificationCubit, NotificationState>(
          builder: (context, state) {
            if (state is NotificationLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is NotificationError) {
              return Center(child: Text(state.message));
            } else if (state is NotificationLoaded) {
              if (state.notifications.isEmpty) {
                return const Center(child: Text('No notifications.'));
              }
              return ListView.builder(
                itemCount: state.notifications.length,
                itemBuilder: (context, index) {
                  final n = state.notifications[index];
                  return ListTile(
                    leading: n.isRead ? const Icon(Icons.notifications_none) : const Icon(Icons.notifications_active, color: Colors.blue),
                    title: Text(n.type ?? 'Notification'),
                    subtitle: Text(n.createdAt.toString()),
                    trailing: n.isRead
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.check),
                            tooltip: 'Mark as read',
                            onPressed: () => context.read<NotificationCubit>().markAsRead(n.id, userId),
                          ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
} 