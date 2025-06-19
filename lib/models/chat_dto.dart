import 'message_dto.dart';

class ChatDto {
  final int userId;
  final String? userName;
  final String? profilePic;
  final MessageDto? lastMessage;
  final int unreadCount;

  ChatDto({
    required this.userId,
    this.userName,
    this.profilePic,
    this.lastMessage,
    required this.unreadCount,
  });

  factory ChatDto.fromJson(Map<String, dynamic> json) => ChatDto(
        userId: json['userId'] as int,
        userName: json['userName'] as String?,
        profilePic: json['profilePic'] as String?,
        lastMessage: json['lastMessage'] != null ? MessageDto.fromJson(json['lastMessage']) : null,
        unreadCount: json['unreadCount'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'userName': userName,
        'profilePic': profilePic,
        'lastMessage': lastMessage?.toJson(),
        'unreadCount': unreadCount,
      };
} 