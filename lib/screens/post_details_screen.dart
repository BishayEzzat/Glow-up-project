import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/feed_dto.dart';
import '../models/post_to_return_dto.dart';
import '../cubit/comments_cubit.dart';
import '../api/comments_service.dart';
import '../api/posts_service.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:visibility_detector/visibility_detector.dart';

class PostDetailsScreen extends StatefulWidget {
  final FeedDto post;
  final int userId;

  const PostDetailsScreen({Key? key, required this.post, required this.userId})
      : super(key: key);

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  bool _isFavorite = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.post.isShared;
  }

  @override
  Widget build(BuildContext context) {
    final postsService = PostsService();
    return BlocProvider(
      create: (_) =>
          CommentsCubit(CommentsService())..fetchComments(widget.post.postId),
      child: Scaffold(
        backgroundColor: const Color(0xFF262424),
        appBar: AppBar(
          title: const Text('Post Details',
              style: TextStyle(color: Color(0xFFFFFF0D))),
          backgroundColor: const Color(0xFF262424),
          iconTheme: const IconThemeData(color: Color(0xFFFF0000)),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF262424),
                        backgroundImage: widget.post.userImage != null &&
                                widget.post.userImage!.isNotEmpty
                            ? NetworkImage(fullImageUrl(widget.post.userImage))
                            : null,
                        child: widget.post.userImage == null ||
                                widget.post.userImage!.isEmpty
                            ? const Icon(Icons.person, color: Color(0xFFFF0000))
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(widget.post.userName ?? 'User',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFFF0D))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (widget.post.caption != null)
                    Text(widget.post.caption!,
                        style: const TextStyle(color: Color(0xFFFFFF0D))),
                  if (widget.post.filesUrls != null &&
                      widget.post.filesUrls!.isNotEmpty)
                    SizedBox(
                      height: 180,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: widget.post.filesUrls!
                            .map((url) => Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: url.toLowerCase().endsWith('.mp4')
                                      ? _VideoPreviewWidget(
                                          videoUrl: fullImageUrl(url))
                                      : CachedNetworkImage(
                                          imageUrl: fullImageUrl(url),
                                          width: 160,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              const Center(
                                                  child:
                                                      CircularProgressIndicator()),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.error,
                                                  color: Colors.red),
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
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                await postsService.likePost(
                                    widget.post.postId, 1);
                                setState(() => _loading = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Liked post')));
                              },
                      ),
                      Text('${widget.post.reactionsCount}',
                          style: const TextStyle(color: Color(0xFFFFFF0D))),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.share, color: Color(0xFFFF0000)),
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                await postsService.sharePost(
                                    1, widget.post.postId);
                                setState(() => _loading = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Post shared')));
                              },
                      ),
                      Text('${widget.post.sharesCount}',
                          style: const TextStyle(color: Color(0xFFFFFF0D))),
                      const Spacer(),
                      IconButton(
                        icon: Icon(_isFavorite ? Icons.star : Icons.star_border,
                            color: const Color(0xFFFF0000)),
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                if (_isFavorite) {
                                  await postsService.deleteFavoritePost(
                                      1, widget.post.postId);
                                  setState(() => _isFavorite = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text('Removed from favorites')));
                                } else {
                                  await postsService.addFavoritePost(
                                      1, widget.post.postId);
                                  setState(() => _isFavorite = true);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('Added to favorites')));
                                }
                                setState(() => _loading = false);
                              },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFFFFFF0D)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('Comments',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Color(0xFFFFFF0D))),
            ),
            Expanded(
              child: BlocBuilder<CommentsCubit, CommentsState>(
                builder: (context, state) {
                  if (state is CommentsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is CommentsError) {
                    return Center(
                        child: Text(state.message,
                            style: const TextStyle(color: Color(0xFFFFFF0D))));
                  } else if (state is CommentsLoaded) {
                    if (state.comments.isEmpty) {
                      return const Center(
                          child: Text('No comments yet.',
                              style: TextStyle(color: Color(0xFFFFFF0D))));
                    }
                    return ListView.builder(
                      itemCount: state.comments.length,
                      itemBuilder: (context, index) {
                        final comment = state.comments[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF262424),
                            backgroundImage: comment.userImage != null
                                ? NetworkImage(comment.userImage!)
                                : null,
                            child: comment.userImage == null
                                ? const Icon(Icons.person,
                                    color: Color(0xFFFF0000))
                                : null,
                          ),
                          title: Text(comment.userName ?? 'User',
                              style: const TextStyle(color: Color(0xFFFFFF0D))),
                          subtitle: Text(comment.text ?? '',
                              style: const TextStyle(color: Color(0xFFFFFF0D))),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            _AddCommentBar(postId: widget.post.postId, userId: widget.userId),
          ],
        ),
      ),
    );
  }
}

class _AddCommentBar extends StatefulWidget {
  final int postId;
  final int userId;

  const _AddCommentBar({Key? key, required this.postId, required this.userId})
      : super(key: key);

  @override
  State<_AddCommentBar> createState() => _AddCommentBarState();
}

class _AddCommentBarState extends State<_AddCommentBar> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: 'Add a comment...',
                  hintStyle: TextStyle(color: Color(0xFFFFFF0D)),
                  filled: true,
                  fillColor: Color(0xFF262424),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Color(0xFFFFFF0D)),
              ),
            ),
            _sending
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFFFF0000)),
                    onPressed: () async {
                      if (_controller.text.trim().isEmpty) return;
                      setState(() => _sending = true);
                      final userId = widget.userId;
                      await context.read<CommentsCubit>().addComment(
                          userId, widget.postId, _controller.text.trim());
                      _controller.clear();
                      setState(() => _sending = false);
                    },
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
            color: const Color(0xFF262424),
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
                  color: const Color(0xFFFF0000)),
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
