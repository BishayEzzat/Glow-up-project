import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../cubit/user_search_cubit.dart';
import '../api/user_service.dart';
import '../models/user_return_dto.dart';
import 'profile_screen.dart';
import '../theme/app_theme.dart';

class UserSearchScreen extends StatefulWidget {
  final int userId;
  const UserSearchScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  final _controller = TextEditingController();
  String _searchTerm = '';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserSearchCubit(UserService())..getAllUsers(),
      child: Scaffold(
        backgroundColor: const Color(0xFF262424),
        appBar: AppBar(
          title: SvgPicture.asset(
            'assets/second_logo.svg',
            height: 30,
          ),
          backgroundColor: AppTheme.surfaceColor,
          iconTheme: const IconThemeData(color: Color(0xFFFF0000)),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.surfaceColor,
                        hintText: 'Search for users...',
                        hintStyle: const TextStyle(color: Color(0xFF939393)),
                        border: OutlineInputBorder(),
                      ),
                      style: const TextStyle(color: Color(0xFF939393)),
                      onChanged: (v) => setState(() => _searchTerm = v),
                      onSubmitted: (v) => context.read<UserSearchCubit>().searchUsers(v),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search, color: Color(0xFFFF0000)),
                    onPressed: () => context.read<UserSearchCubit>().searchUsers(_controller.text),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<UserSearchCubit, UserSearchState>(
                builder: (context, state) {
                  if (state is UserSearchLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is UserSearchError) {
                    return Center(child: Text(state.message));
                  } else if (state is UserSearchLoaded) {
                    if (state.users.isEmpty) {
                      return const Center(child: Text('No users found.'));
                    }
                    return ListView.builder(
                      itemCount: state.users.length,
                      itemBuilder: (context, index) {
                        final user = state.users[index];
                        final isMe = user.userId == widget.userId;
                        return ListTile(
                          leading: user.profilePic != null
                              ? CircleAvatar(backgroundImage: NetworkImage(user.profilePic!))
                              : const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(user.userName ?? 'User'),
                          subtitle: Text(user.email ?? ''),
                          trailing: isMe
                              ? null
                              : user.isFollowing == true
                                  ? TextButton(
                                      onPressed: () => context.read<UserSearchCubit>().unfollowUser(widget.userId, user.userId),
                                      child: const Text('Unfollow'),
                                    )
                                  : TextButton(
                                      onPressed: () => context.read<UserSearchCubit>().followUser(widget.userId, user.userId),
                                      child: const Text('Follow'),
                                    ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProfileScreen(userId: user.userId),
                            ),
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
} 