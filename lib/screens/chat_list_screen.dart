import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../cubit/direct_message_cubit.dart';
import '../api/direct_message_service.dart';
import '../models/message_dto.dart';
import 'chat_screen.dart';
import '../theme/app_theme.dart';

class ChatListScreen extends StatelessWidget {
  final int userId;
  const ChatListScreen({Key? key, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DirectMessageCubit(DirectMessageService())..fetchChats(userId),
      child: Scaffold(
        backgroundColor: Colors.grey[850], // Dark background
        appBar: AppBar(
          title: SvgPicture.asset(
            'assets/second_logo.svg',
            height: 30,
          ),
          backgroundColor: AppTheme.surfaceColor, // App bar background
        ),
        body: BlocBuilder<DirectMessageCubit, DmState>(
          builder: (context, state) {
            if (state is DmLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is DmChatsLoaded) {
              if (state.chats.isEmpty) {
                return const Center(child: Text('No chats yet.'));
              }
              return ListView.builder(
                itemCount: state.chats.length,
                itemBuilder: (context, index) {
                  final chat = state.chats[index];
                  return ListTile(
                    leading: chat.profilePic != null
                        ? CircleAvatar(backgroundImage: NetworkImage(chat.profilePic!))
                        : const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(chat.userName ?? 'User'),
                    subtitle: chat.lastMessage != null ? Text(chat.lastMessage!.content ?? '') : null,
                    trailing: chat.unreadCount > 0
                        ? CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.red,
                            child: Text('${chat.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                          )
                        : null,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            otherUserId: chat.userId,
                            userName: chat.userName ?? 'User',
                            currentUserId: userId,
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            } else if (state is DmError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: null,
          onPressed: () async {
            final controller = TextEditingController();
            final result = await showDialog<Map<String, dynamic>>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Start New Chat'),
                content: TextField(
                  controller: controller,
                  decoration: const InputDecoration(hintText: 'Enter user ID'),
                  keyboardType: TextInputType.number,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final id = int.tryParse(controller.text);
                      if (id != null) {
                        Navigator.of(context).pop({'userId': id});
                      }
                    },
                    child: const Text('Start'),
                  ),
                ],
              ),
            );
            if (result != null && result['userId'] != null) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    otherUserId: result['userId'],
                    userName: 'User ${result['userId']}',
                    currentUserId: userId,
                  ),
                ),
              );
            }
          },
          child: const Icon(Icons.chat),
        ),
      ),
    );
  }
} 