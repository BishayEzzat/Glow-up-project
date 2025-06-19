import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/chat_dto.dart';
import '../models/message_dto.dart';
import '../api/direct_message_service.dart';

abstract class DmState {}
class DmInitial extends DmState {}
class DmLoading extends DmState {}
class DmChatsLoaded extends DmState {
  final List<ChatDto> chats;
  DmChatsLoaded(this.chats);
}
class DmMessagesLoaded extends DmState {
  final List<MessageDto> messages;
  final int otherUserId;
  DmMessagesLoaded(this.messages, this.otherUserId);
}
class DmError extends DmState {
  final String message;
  DmError(this.message);
}

class DirectMessageCubit extends Cubit<DmState> {
  final DirectMessageService _service;
  DirectMessageCubit(this._service) : super(DmInitial());

  Future<void> fetchChats(int userId) async {
    emit(DmLoading());
    final chats = await _service.getChats(userId);
    emit(DmChatsLoaded(chats));
  }

  Future<void> fetchMessages(int userId, int otherUserId) async {
    emit(DmLoading());
    final messages = await _service.getMessages(userId, otherUserId);
    emit(DmMessagesLoaded(messages, otherUserId));
  }

  Future<void> sendMessage(int senderId, int recipientId, String content) async {
    emit(DmLoading());
    final msg = await _service.sendMessage(senderId, recipientId, content);
    if (msg != null) {
      await fetchMessages(senderId, recipientId);
    } else {
      emit(DmError('Failed to send message'));
    }
  }

  Future<void> markAsRead(int userId, int senderId) async {
    await _service.markAsRead(userId, senderId);
    await fetchChats(userId);
  }
} 