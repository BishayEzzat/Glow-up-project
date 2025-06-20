import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/bh_post_to_return_dto.dart';
import '../cubit/blackhat_cubit.dart';
import '../api/blackhat_service.dart';
import '../models/bh_comment_to_return_dto.dart';
import '../cubit/comments_cubit.dart';
import '../api/comments_service.dart';
import '../theme/app_theme.dart';
import 'dart:io'; // Needed for File if displaying local images
import 'package:image_picker/image_picker.dart';

// TODO: Add media picker and display for BlackHat post and comments if required
// (Currently only text comments are supported)

class BlackHatPostDetailsScreen extends StatefulWidget {
  final BHPostToReturnDto post;
  final int userId;
  const BlackHatPostDetailsScreen({Key? key, required this.post, required this.userId}) : super(key: key);

  @override
  State<BlackHatPostDetailsScreen> createState() => _BlackHatPostDetailsScreenState();
}

class _BlackHatPostDetailsScreenState extends State<BlackHatPostDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BlackHatCubit(BlackHatService())..fetchComments(widget.post.postId),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceColor,
          title: SvgPicture.asset(
            'assets/second_logo.svg',
            height: 30,
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.post.caption ?? '', style: const TextStyle(color: Color(0xFFFFFF0D))),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.thumb_up, color: Color(0xFFFF0000)),
                        onPressed: () async {
                          await context.read<BlackHatCubit>().likePost(widget.post.postId, widget.userId);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Liked post')));
                        },
                      ),
                      Text('${widget.post.likesCount}', style: const TextStyle(color: Color(0xFFFFFF0D))),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.thumb_down, color: Color(0xFFFF0000)),
                        onPressed: () async {
                          await context.read<BlackHatCubit>().unlikePost(widget.post.postId, widget.userId);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unliked post')));
                        },
                      ),
                      const Spacer(),
                      Text(widget.post.date ?? '', style: const TextStyle(color: Color(0xFFFFFF0D))),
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
              child: BlocBuilder<BlackHatCubit, BlackHatState>(
                builder: (context, state) {
                  if (state is BlackHatLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is BlackHatLoaded) {
                    if (state.comments.isEmpty) {
                      return const Center(child: Text('No comments yet.'));
                    }
                    return ListView.builder(
                      itemCount: state.comments.length,
                      itemBuilder: (context, index) {
                        final comment = state.comments[index];
                        return ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.person)),
                          title: Text('User ${comment.userId}'),
                          subtitle: Text(comment.text ?? ''),
                        );
                      },
                    );
                  } else if (state is BlackHatError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            _AddBlackHatCommentBar(postId: widget.post.postId, userId: widget.userId),
          ],
        ),
      ),
    );
  }
}

class _AddBlackHatCommentBar extends StatefulWidget {
  final int postId;
  final int userId;
  const _AddBlackHatCommentBar({Key? key, required this.postId, required this.userId}) : super(key: key);

  @override
  State<_AddBlackHatCommentBar> createState() => _AddBlackHatCommentBarState();
}

class _AddBlackHatCommentBarState extends State<_AddBlackHatCommentBar> {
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
                      await context.read<BlackHatCubit>().addComment(widget.postId, widget.userId, _controller.text.trim());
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