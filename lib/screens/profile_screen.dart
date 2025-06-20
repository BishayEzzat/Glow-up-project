import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/profile_cubit.dart';
import '../api/profile_service.dart';
import '../models/feed_dto.dart';
import 'edit_profile_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileScreen extends StatelessWidget {
  final int userId;

  const ProfileScreen({Key? key, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(ProfileService())..fetchProfile(userId),
      child: Scaffold(
        backgroundColor: const Color(0xFF262424),
        appBar: AppBar(
          title:
              const Text('Profile', style: TextStyle(color: Color(0xFF939393))),
          backgroundColor: const Color(0xFF262424),
          iconTheme: const IconThemeData(color: Color(0xFFFF0000)),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFFFF0000)),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditProfileScreen(userId: userId),
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProfileError) {
              return Center(child: Text(state.message));
            } else if (state is ProfileLoaded) {
              final profile = state.profile;
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (profile.coverPic != null)
                      CachedNetworkImage(
                        imageUrl: fullImageUrl(profile.coverPic!),
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            const CircularProgressIndicator(),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    const SizedBox(height: 8),
                    CircleAvatar(
                      radius: 48,
                      backgroundImage: profile.profilePic != null
                          ? CachedNetworkImageProvider(
                              fullImageUrl(profile.profilePic!))
                          : null,
                      child: profile.profilePic == null
                          ? const Icon(Icons.person, size: 48)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text('${profile.firstName ?? ''} ${profile.lastName ?? ''}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20)),
                    if (profile.bio != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(profile.bio!),
                      ),
                    Text(profile.email ?? ''),
                    Text(profile.phone ?? ''),
                    Text(profile.address ?? ''),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () {
                            context.read<ProfileCubit>().fetchFollowers(userId);
                            showModalBottomSheet(
                              context: context,
                              builder: (_) =>
                                  _FollowersList(followers: state.followers),
                            );
                          },
                          child: Text('Followers (${profile.followersCount})'),
                        ),
                        const SizedBox(width: 16),
                        TextButton(
                          onPressed: () {
                            context.read<ProfileCubit>().fetchFollowees(userId);
                            showModalBottomSheet(
                              context: context,
                              builder: (_) => _FollowersList(
                                  followers: state.followees,
                                  title: 'Following'),
                            );
                          },
                          child: Text('Following (${profile.followingCount})'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _FollowersList extends StatelessWidget {
  final List followers;
  final String title;

  const _FollowersList(
      {Key? key, required this.followers, this.title = 'Followers'})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          if (followers.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('No users found.'),
            )
          else
            ...followers.map((f) => ListTile(
                  leading: f.profilePic != null
                      ? CircleAvatar(
                          backgroundImage:
                              CachedNetworkImageProvider(f.profilePic!))
                      : const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(f.userName ?? ''),
                  subtitle: f.dateOfFollowing != null
                      ? Text('Since ${f.dateOfFollowing}')
                      : null,
                )),
        ],
      ),
    );
  }
}
