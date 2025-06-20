import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:glowup_flutter/screens/add_post_screen.dart';
import '../cubit/profile_cubit.dart';
import '../api/profile_service.dart';
import '../models/feed_dto.dart';
import '../models/user_profile_dto.dart';
import 'edit_profile_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import 'post_details_screen.dart';
import '../api/api_client.dart';
import '../cubit/feed_cubit.dart';

class ProfileScreen extends StatefulWidget {
  final int userId;

  const ProfileScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProfileCubit(ProfileService())..fetchProfile(widget.userId),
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
              icon: const Icon(Icons.edit, color: Color(0xFFFF0000)),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditProfileScreen(userId: widget.userId),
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
              return NestedScrollView(
                headerSliverBuilder:
                    (BuildContext context, bool innerBoxIsScrolled) {
                  return <Widget>[
                    SliverToBoxAdapter(
                      child: _ProfileHeader(profile: state.profile),
                    ),
                  ];
                },
                body: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(icon: Icon(Icons.grid_on)),
                        Tab(icon: Icon(Icons.favorite_border)),
                        Tab(icon: Icon(Icons.repeat)),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _PostGridView(posts: state.userPosts, userId: widget.userId),
                          _PostGridView(posts: state.favoritePosts, userId: widget.userId),
                          _PostGridView(posts: state.sharedPosts, userId: widget.userId),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: Builder(
          builder: (context) {
            // This context has access to FeedCubit if ProfileScreen is under MainShell
            return FloatingActionButton(
              onPressed: () {
                final feedCubit = context.read<FeedCubit>();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: feedCubit,
                      child: AddPostScreen(userId: widget.userId),
                    ),
                  ),
                );
              },
              child: const Icon(Icons.add),
            );
          }
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserProfileDto profile;
  const _ProfileHeader({Key? key, required this.profile}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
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
            Text('Followers (${profile.followersCount})'),
            const SizedBox(width: 16),
            Text('Following (${profile.followingCount})'),
          ],
        ),
      ],
    );
  }
}

class _PostGridView extends StatelessWidget {
  final List<FeedDto> posts;
  final int userId;

  const _PostGridView({Key? key, required this.posts, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return const Center(child: Text('No posts yet.'));
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        final imageUrl = post.filesUrls?.isNotEmpty == true ? post.filesUrls!.first : null;

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    PostDetailsScreen(post: post, userId: userId),
              ),
            );
          },
          child: imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: fullImageUrl(imageUrl),
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.grey[800]),
                  errorWidget: (context, url, error) => Container(color: Colors.grey[800], child: const Icon(Icons.error)),
                )
              : Container(
                  color: Colors.grey[800],
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Text(post.caption ?? '', maxLines: 5, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
