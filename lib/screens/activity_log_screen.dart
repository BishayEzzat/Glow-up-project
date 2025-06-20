import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../cubit/activity_log_cubit.dart';
import '../api/activity_log_service.dart';
import '../models/activity_log_dto.dart';
import '../theme/app_theme.dart';

class ActivityLogScreen extends StatefulWidget {
  final int userId;
  const ActivityLogScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ActivityLogScreen> createState() => _ActivityLogScreenState();
}

class _ActivityLogScreenState extends State<ActivityLogScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ActivityLogCubit(ActivityLogService())..fetchUserLogs(widget.userId),
      child: Scaffold(
        backgroundColor: const Color(0xFF262424),
        appBar: AppBar(
          title: SvgPicture.asset(
            'assets/second_logo.svg',
            height: 30,
          ),
          backgroundColor: AppTheme.surfaceColor,
          iconTheme: const IconThemeData(color: Color(0xFFFF0000)),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'General'),
              Tab(text: 'BlackHat'),
            ],
            onTap: (index) {
              final cubit = context.read<ActivityLogCubit>();
              if (index == 0) {
                cubit.fetchUserLogs(widget.userId);
              } else {
                cubit.fetchBlackHatLogs(widget.userId);
              }
            },
          ),
        ),
        body: BlocBuilder<ActivityLogCubit, ActivityLogState>(
          builder: (context, state) {
            if (state is ActivityLogLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ActivityLogError) {
              return Center(child: Text(state.message));
            } else if (state is ActivityLogLoaded) {
              if (state.logs.isEmpty) {
                return const Center(child: Text('No activity logs.'));
              }
              return ListView.builder(
                itemCount: state.logs.length,
                itemBuilder: (context, index) {
                  final log = state.logs[index];
                  return ListTile(
                    leading: log.userProfilePic != null
                        ? CircleAvatar(backgroundImage: NetworkImage(log.userProfilePic!))
                        : const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(log.activityType ?? 'Activity'),
                    subtitle: Text(log.createdAt ?? ''),
                    trailing: log.additionalInfo != null ? Text(log.additionalInfo!) : null,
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