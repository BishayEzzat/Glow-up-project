import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/feed_dto.dart';
import '../models/post_to_return_dto.dart';
import '../cubit/comments_cubit.dart';
import '../api/comments_service.dart';
import '../api/posts_service.dart';

class PostDetailsScreen extends StatefulWidget {
  final FeedDto post;
  final int userId;
  const PostDetailsScreen({Key? key, required this.post, required this.userId}) : super(key: key);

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
      create: (_) => CommentsCubit(CommentsService())..fetchComments(widget.post.postId),
      child: Scaffold(
        appBar: AppBar(title: const Text('Post Details')),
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
                        backgroundImage: widget.post.userImage != null ? NetworkImage(widget.post.userImage!) : null,
                        child: widget.post.userImage == null ? const Icon(Icons.person) : null,
                      ),
                      const SizedBox(width: 8),
                      Text(widget.post.userName ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (widget.post.caption != null) Text(widget.post.caption!),
                  if (widget.post.filesUrls != null && widget.post.filesUrls!.isNotEmpty)
                    SizedBox(
                      height: 180,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: widget.post.filesUrls!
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
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                await postsService.likePost(widget.post.postId, 1);
                                setState(() => _loading = false);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Liked post')));
                              },
                      ),
                      Text('${widget.post.reactionsCount}'),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.share),
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                await postsService.sharePost(1, widget.post.postId);
                                setState(() => _loading = false);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post shared')));
                              },
                      ),
                      Text('${widget.post.sharesCount}'),
                      const Spacer(),
                      IconButton(
                        icon: Icon(_isFavorite ? Icons.star : Icons.star_border),
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                if (_isFavorite) {
                                  await postsService.deleteFavoritePost(1, widget.post.postId);
                                  setState(() => _isFavorite = false);
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from favorites')));
                                } else {
                                  await postsService.addFavoritePost(1, widget.post.postId);
                                  setState(() => _isFavorite = true);
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to favorites')));
                                }
                                setState(() => _loading = false);
                              },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('Comments', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: BlocBuilder<CommentsCubit, CommentsState>(
                builder: (context, state) {
                  if (state is CommentsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is CommentsError) {
                    return Center(child: Text(state.message));
                  } else if (state is CommentsLoaded) {
                    if (state.comments.isEmpty) {
                      return const Center(child: Text('No comments yet.'));
                    }
                    return ListView.builder(
                      itemCount: state.comments.length,
                      itemBuilder: (context, index) {
                        final comment = state.comments[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: comment.userImage != null ? NetworkImage(comment.userImage!) : null,
                            child: comment.userImage == null ? const Icon(Icons.person) : null,
                          ),
                          title: Text(comment.userName ?? 'User'),
                          subtitle: Text(comment.text ?? ''),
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
  const _AddCommentBar({Key? key, required this.postId, required this.userId}) : super(key: key);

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
                decoration: const InputDecoration(hintText: 'Add a comment...'),
              ),
            ),
            _sending
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () async {
                      if (_controller.text.trim().isEmpty) return;
                      setState(() => _sending = true);
                      final userId = widget.userId;
                      await context.read<CommentsCubit>().addComment(userId, widget.postId, _controller.text.trim());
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