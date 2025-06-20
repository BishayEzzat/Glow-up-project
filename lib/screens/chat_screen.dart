import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/direct_message_cubit.dart';
import '../api/direct_message_service.dart';
import '../models/message_dto.dart';

class ChatScreen extends StatefulWidget {
  final int otherUserId;
  final String userName;
  final int currentUserId;
  const ChatScreen({Key? key, required this.otherUserId, required this.userName, required this.currentUserId}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DirectMessageCubit(DirectMessageService())..fetchMessages(widget.currentUserId, widget.otherUserId),
      child: Scaffold(
        backgroundColor: const Color(0xFF262424),
        appBar: AppBar(
          title: Text(widget.userName, style: const TextStyle(color: Color(0xFF939393))),
          backgroundColor: const Color(0xFF262424),
          iconTheme: const IconThemeData(color: Color(0xFFFF0000)),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<DirectMessageCubit, DmState>(
                builder: (context, state) {
                  if (state is DmLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is DmError) {
                    return Center(child: Text(state.message, style: const TextStyle(color: Color(0xFFFFFF0D))));
                  } else if (state is DmMessagesLoaded) {
                    if (state.messages.isEmpty) {
                      return const Center(child: Text('No messages yet.', style: TextStyle(color: Color(0xFFFFFF0D))));
                    }
                    return ListView.builder(
                      reverse: true,
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final msg = state.messages[state.messages.length - 1 - index];
                        final isMe = msg.senderId == widget.currentUserId;
                        return Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isMe ? const Color(0xFFFF0000) : const Color(0xFF262424),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              msg.content ?? '',
                              style: const TextStyle(color: Color(0xFF939393)),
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
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(hintText: 'Type a message...'),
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
                              await context.read<DirectMessageCubit>().sendMessage(widget.currentUserId, widget.otherUserId, _controller.text.trim());
                              _controller.clear();
                              setState(() => _sending = false);
                            },
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 