import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/notification_dto.dart';
import '../api/notification_service.dart';

abstract class NotificationState {}
class NotificationInitial extends NotificationState {}
class NotificationLoading extends NotificationState {}
class NotificationLoaded extends NotificationState {
  final List<NotificationDto> notifications;
  NotificationLoaded(this.notifications);
}
class NotificationError extends NotificationState {
  final String message;
  NotificationError(this.message);
}

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationService _service;
  NotificationCubit(this._service) : super(NotificationInitial());

  Future<void> fetchNotifications(int userId) async {
    emit(NotificationLoading());
    try {
      final notifications = await _service.getNotifications(userId);
      emit(NotificationLoaded(notifications));
    } catch (e) {
      emit(NotificationError('Failed to load notifications'));
    }
  }

  Future<void> markAllAsRead(int userId) async {
    await _service.markAllAsRead(userId);
    await fetchNotifications(userId);
  }

  Future<void> markAsRead(int notificationId, int userId) async {
    await _service.markAsRead(notificationId, userId);
    await fetchNotifications(userId);
  }
} 