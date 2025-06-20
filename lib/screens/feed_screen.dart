import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../api/posts_service.dart';
import '../api/api_client.dart';
import '../cubit/feed_cubit.dart';
import '../models/feed_dto.dart';
import 'post_details_screen.dart';
import '../theme/app_theme.dart';
import 'add_post_screen.dart';

class FeedScreen extends StatefulWidget {
  final int userId;

  const FeedScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _scrollController = ScrollController();
  String? _selectedFeel;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          _buildFilterBar(),
          Expanded(
            child: BlocBuilder<FeedCubit, FeedState>(
              builder: (context, state) {
                if (state is FeedInitial || state is FeedLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is FeedError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.read<FeedCubit>().fetchFeed(
                                feel: _selectedFeel,
                              ),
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
                    onRefresh: () => context.read<FeedCubit>().refreshFeed(
                          feel: _selectedFeel,
                        ),
                    child: ListView.builder(
                      itemCount: state.hasReachedMax
                          ? state.feed.length
                          : state.feed.length + 1,
                      controller: _scrollController,
                      itemBuilder: (context, index) {
                        if (index >= state.feed.length) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final post = state.feed[index];
                        return _PostCard(post: post, userId: widget.userId);
                      },
                    ),
                  );
                }
                return const Center(child: Text('Loading feed...'));
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'feed_fab',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: BlocProvider.of<FeedCubit>(context),
                child: AddPostScreen(userId: widget.userId),
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterBar() {
    const feels = ['happy', 'sad', 'relax', 'motivated'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      color: AppTheme.surfaceColor,
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: feels.map((feel) {
              final isSelected = _selectedFeel == feel;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ChoiceChip(
                  label: Text(feel.capitalize()),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedFeel = feel;
                      } else {
                        _selectedFeel = null;
                      }
                    });
                    context.read<FeedCubit>().refreshFeed(feel: _selectedFeel);
                  },
                  backgroundColor: Colors.grey[800],
                  selectedColor: AppTheme.primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[300],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) context.read<FeedCubit>().fetchFeed(feel: _selectedFeel);
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

class _PostCard extends StatelessWidget {
  final FeedDto post;
  final int userId;

  const _PostCard({Key? key, required this.post, required this.userId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PostDetailsScreen(post: post, userId: userId),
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
                  CircleAvatar(
                    backgroundImage: post.userImage != null
                        ? CachedNetworkImageProvider(
                            fullImageUrl(post.userImage!))
                        : null,
                    child: post.userImage == null
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Text(post.userName ?? 'User',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              if (post.caption != null) Text(post.caption!),
              if (post.postType == 'share' && post.sharedPost != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: _SharedPostCard(post: post.sharedPost!),
                )
              else if (post.filesUrls != null && post.filesUrls!.isNotEmpty)
                SizedBox(
                  height: 180,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: post.filesUrls!
                        .map((url) => Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: url != null &&
                                      url.toLowerCase().endsWith('.mp4')
                                  ? _VideoPreviewWidget(
                                      videoUrl: fullImageUrl(url))
                                  : CachedNetworkImage(
                                      imageUrl: fullImageUrl(url),
                                      width: 160,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) =>
                                          Container(
                                        width: 160,
                                        color: Colors.grey[300],
                                        child: const Center(
                                            child:
                                                CircularProgressIndicator()),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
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
                    icon: const Icon(Icons.thumb_up,
                        color: Color(0xFFFF0000)),
                    onPressed: () async {
                      await context
                          .read<FeedCubit>()
                          .likePost(post.postId, userId);
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Liked post')));
                    },
                  ),
                  Text('${post.reactionsCount}',
                      style: const TextStyle(color: Color(0xFFFFFF0D))),
                  const SizedBox(width: 16),
                  const Icon(Icons.comment,
                      size: 18, color: Color(0xFFFF0000)),
                  const SizedBox(width: 4),
                  Text('${post.commentsCount}',
                      style: const TextStyle(color: Color(0xFFFFFF0D))),
                  const SizedBox(width: 16),
                  IconButton(
                    icon:
                        const Icon(Icons.share, color: Color(0xFFFF0000)),
                    onPressed: () async {
                      await context
                          .read<FeedCubit>()
                          .sharePost(userId, post.postId);
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Post shared')));
                    },
                  ),
                  Text('${post.sharesCount}',
                      style: const TextStyle(color: Color(0xFFFFFF0D))),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                        post.isShared ? Icons.star : Icons.star_border),
                    onPressed: () async {
                      if (post.isShared) {
                        await context
                            .read<FeedCubit>()
                            .unfavoritePost(userId, post.postId);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Removed from favorites')));
                      } else {
                        await context
                            .read<FeedCubit>()
                            .favoritePost(userId, post.postId);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Added to favorites')));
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
  }
}

class _SharedPostCard extends StatelessWidget {
  final FeedDto post;

  const _SharedPostCard({Key? key, required this.post}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade700, width: 1),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundImage: post.userImage != null
                      ? CachedNetworkImageProvider(
                          fullImageUrl(post.userImage!))
                      : null,
                  child: post.userImage == null
                      ? const Icon(Icons.person, size: 12)
                      : null,
                ),
                const SizedBox(width: 8),
                Text(post.userName ?? 'User',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            if (post.caption != null) Text(post.caption!),
            if (post.filesUrls != null && post.filesUrls!.isNotEmpty)
              SizedBox(
                height: 150,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: post.filesUrls!
                      .map((url) => Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: url != null &&
                                    url.toLowerCase().endsWith('.mp4')
                                ? _VideoPreviewWidget(
                                    videoUrl: fullImageUrl(url))
                                : CachedNetworkImage(
                                    imageUrl: fullImageUrl(url),
                                    width: 130,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) =>
                                        Container(
                                      width: 130,
                                      color: Colors.grey[300],
                                      child: const Center(
                                          child:
                                              CircularProgressIndicator()),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      width: 130,
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.error),
                                    ),
                                  ),
                          ))
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VideoPreviewWidget extends StatefulWidget {
  final String videoUrl;

  const _VideoPreviewWidget({Key? key, required this.videoUrl})
      : super(key: key);

  @override
  State<_VideoPreviewWidget> createState() => _VideoPreviewWidgetState();
}

class _VideoPreviewWidgetState extends State<_VideoPreviewWidget> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _visible = false;

  void _initController() {
    if (_controller == null) {
      _controller = VideoPlayerController.network(widget.videoUrl)
        ..initialize().then((_) {
          if (mounted) setState(() => _initialized = true);
        });
    }
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
    _initialized = false;
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key(widget.videoUrl),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1) {
          _initController();
        } else {
          _disposeController();
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 160,
            height: 180,
            color: Colors.black12,
            child: _initialized && _controller != null
                ? AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: VideoPlayer(_controller!),
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
          if (_initialized && _controller != null)
            IconButton(
              icon: Icon(
                  _controller!.value.isPlaying
                      ? Icons.pause_circle
                      : Icons.play_circle,
                  size: 48,
                  color: Colors.white),
              onPressed: () {
                setState(() {
                  if (_controller!.value.isPlaying) {
                    _controller!.pause();
                  } else {
                    _controller!.play();
                  }
                });
              },
            ),
        ],
      ),
    );
  }
}
