import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../api/posts_service.dart';
import '../cubit/feed_cubit.dart';
import '../models/feed_dto.dart';
import 'post_details_screen.dart';
import 'add_post_screen.dart';

class FeedScreen extends StatefulWidget {
  final int userId;
  const FeedScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FeedCubit>(
      create: (_) {
        final cubit = FeedCubit(PostsService(), widget.userId);
        cubit.fetchFeed();
        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Feed')),
        body: BlocBuilder<FeedCubit, FeedState>(
          builder: (context, state) {
            print(state);

            if (state is FeedLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is FeedError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<FeedCubit>().fetchFeed(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            } else if (state is FeedLoaded) {
              if (state.feed.isEmpty) {
                return const Center(child: Text('No posts yet.'));
              }
              return RefreshIndicator(
                onRefresh: () => context.read<FeedCubit>().refreshFeed(),
                child: ListView.builder(
                  itemCount: state.feed.length,
                  itemBuilder: (context, index) {
                    final post = state.feed[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PostDetailsScreen(post: post, userId: widget.userId),
                          ),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundImage: post.userImage != null 
                                      ? CachedNetworkImageProvider(post.userImage!) 
                                      : null,
                                    child: post.userImage == null ? const Icon(Icons.person) : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(post.userName ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold)),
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
                                              child: CachedNetworkImage(
                                                imageUrl: url,
                                                width: 160,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) => Container(
                                                  width: 160,
                                                  color: Colors.grey[300],
                                                  child: const Center(child: CircularProgressIndicator()),
                                                ),
                                                errorWidget: (context, url, error) => Container(
                                                  width: 160,
                                                  color: Colors.grey[300],
                                                  child: const Icon(Icons.error),
                                                ),
                                              ),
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
                                      await context.read<FeedCubit>().likePost(post.postId, widget.userId);
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Liked post')));
                                    },
                                  ),
                                  Text('${post.reactionsCount}'),
                                  const SizedBox(width: 16),
                                  Icon(Icons.comment, size: 18),
                                  const SizedBox(width: 4),
                                  Text('${post.commentsCount}'),
                                  const SizedBox(width: 16),
                                  IconButton(
                                    icon: const Icon(Icons.share),
                                    onPressed: () async {
                                      await context.read<FeedCubit>().sharePost(widget.userId, post.postId);
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post shared')));
                                    },
                                  ),
                                  Text('${post.sharesCount}'),
                                  const Spacer(),
                                  IconButton(
                                    icon: Icon(post.isShared ? Icons.star : Icons.star_border),
                                    onPressed: () async {
                                      if (post.isShared) {
                                        await context.read<FeedCubit>().unfavoritePost(widget.userId, post.postId);
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from favorites')));
                                      } else {
                                        await context.read<FeedCubit>().favoritePost(widget.userId, post.postId);
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to favorites')));
                                      }
                                    },
                                  ),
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
            return const Center(child: Text('Loading feed...'));
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AddPostScreen(userId: widget.userId),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
} 