class MessageDto {
  final int id;
  final int senderId;
  final String? senderName;
  final String? senderProfilePic;
  final int recipientId;
  final String? recipientName;
  final String? recipientProfilePic;
  final String? content;
  final String? sentAt;
  final bool isRead;

  MessageDto({
    required this.id,
    required this.senderId,
    this.senderName,
    this.senderProfilePic,
    required this.recipientId,
    this.recipientName,
    this.recipientProfilePic,
    this.content,
    this.sentAt,
    required this.isRead,
  });

  factory MessageDto.fromJson(Map<String, dynamic> json) => MessageDto(
        id: json['id'] as int,
        senderId: json['senderId'] as int,
        senderName: json['senderName'] as String?,
        senderProfilePic: json['senderProfilePic'] as String?,
        recipientId: json['recipientId'] as int,
        recipientName: json['recipientName'] as String?,
        recipientProfilePic: json['recipientProfilePic'] as String?,
        content: json['content'] as String?,
        sentAt: json['sentAt'] as String?,
        isRead: json['isRead'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'senderName': senderName,
        'senderProfilePic': senderProfilePic,
        'recipientId': recipientId,
        'recipientName': recipientName,
        'recipientProfilePic': recipientProfilePic,
        'content': content,
        'sentAt': sentAt,
        'isRead': isRead,
      };
} 