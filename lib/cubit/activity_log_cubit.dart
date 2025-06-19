import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/activity_log_dto.dart';
import '../api/activity_log_service.dart';

abstract class ActivityLogState {}
class ActivityLogInitial extends ActivityLogState {}
class ActivityLogLoading extends ActivityLogState {}
class ActivityLogLoaded extends ActivityLogState {
  final List<ActivityLogDto> logs;
  ActivityLogLoaded(this.logs);
}
class ActivityLogError extends ActivityLogState {
  final String message;
  ActivityLogError(this.message);
}

class ActivityLogCubit extends Cubit<ActivityLogState> {
  final ActivityLogService _service;
  ActivityLogCubit(this._service) : super(ActivityLogInitial());

  Future<void> fetchUserLogs(int userId) async {
    emit(ActivityLogLoading());
    try {
      final logs = await _service.getUserActivityLogs(userId);
      emit(ActivityLogLoaded(logs));
    } catch (e) {
      emit(ActivityLogError('Failed to load activity logs'));
    }
  }

  Future<void> fetchBlackHatLogs(int userId) async {
    emit(ActivityLogLoading());
    try {
      final logs = await _service.getBlackHatUserActivities(userId);
      emit(ActivityLogLoaded(logs));
    } catch (e) {
      emit(ActivityLogError('Failed to load BlackHat activity logs'));
    }
  }
} 