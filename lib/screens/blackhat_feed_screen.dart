import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../cubit/blackhat_cubit.dart';
import '../api/blackhat_service.dart';
import '../models/bh_post_to_return_dto.dart';
import '../theme/app_theme.dart';
import 'blackhat_post_details_screen.dart';
import 'add_blackhat_post_screen.dart';

class BlackHatFeedScreen extends StatelessWidget {
  final int userId;
  const BlackHatFeedScreen({Key? key, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BlackHatCubit(BlackHatService())..fetchPosts(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceColor,
          title: SvgPicture.asset(
            'assets/second_logo.svg',
            height: 30,
          ),
        ),
        body: BlocBuilder<BlackHatCubit, BlackHatState>(
          builder: (context, state) {
            if (state is BlackHatLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is BlackHatError) {
              return Center(child: Text(state.message));
            } else if (state is BlackHatLoaded) {
              if (state.posts.isEmpty) {
                return const Center(child: Text('No posts yet.'));
              }
              return RefreshIndicator(
                onRefresh: () => context.read<BlackHatCubit>().fetchPosts(),
                child: ListView.builder(
                  itemCount: state.posts.length,
                  itemBuilder: (context, index) {
                    final post = state.posts[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BlackHatPostDetailsScreen(post: post, userId: userId),
                          ),
                        );
                      },
                      child: Card(
                        color: AppTheme.surfaceColor,
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(child: Text(post.userId.toString())),
                                  const SizedBox(width: 8),
                                  Text('User ${post.userId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Spacer(),
                                  if (post.categoty != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(post.categoty!),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (post.caption != null) Text(post.caption!),
                              if (post.filesUrls != null && post.filesUrls!.isNotEmpty)
                                SizedBox(
                                  height: 180,
                                  child: ListView(
                                    scrollDirection: Axis.horizontal,
                                    children: post.filesUrls!
                                        .map((url) => Padding(
                                              padding: const EdgeInsets.only(right: 8.0),
                                              child: Image.network(url, width: 160, fit: BoxFit.cover),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.thumb_up),
                                    onPressed: () async {
                                      await context.read<BlackHatCubit>().likePost(post.postId, userId);
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Liked post')));
                                    },
                                  ),
                                  Text('${post.likesCount}'),
                                  const SizedBox(width: 16),
                                  IconButton(
                                    icon: const Icon(Icons.thumb_down),
                                    onPressed: () async {
                                      await context.read<BlackHatCubit>().unlikePost(post.postId, userId);
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unliked post')));
                                    },
                                  ),
                                  const Spacer(),
                                  Text(post.date ?? ''),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: AddBlackHatFAB(userId: userId),
      ),
    );
  }
}

class AddBlackHatFAB extends StatelessWidget {
  final int userId;
  const AddBlackHatFAB({Key? key, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: null,
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddBlackHatPostScreen(userId: userId),
          ),
        );
      },
      child: const Icon(Icons.add),
    );
  }
} 