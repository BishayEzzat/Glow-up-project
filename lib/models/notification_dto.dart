class NotificationDto {
  final int id;
  final int recipientId;
  final int? senderId;
  final SenderDto? sender;
  final String? type;
  final int? targetId;
  final DateTime createdAt;
  final bool isRead;

  NotificationDto({
    required this.id,
    required this.recipientId,
    this.senderId,
    this.sender,
    this.type,
    this.targetId,
    required this.createdAt,
    required this.isRead,
  });

  factory NotificationDto.fromJson(Map<String, dynamic> json) => NotificationDto(
        id: json['id'] as int,
        recipientId: json['recipientId'] as int,
        senderId: json['senderId'] as int?,
        sender: json['sender'] != null ? SenderDto.fromJson(json['sender']) : null,
        type: json['type'] as String?,
        targetId: json['targetId'] as int?,
        createdAt: DateTime.parse(json['createdAt']),
        isRead: json['isRead'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipientId': recipientId,
        'senderId': senderId,
        'sender': sender?.toJson(),
        'type': type,
        'targetId': targetId,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };
}

class SenderDto {
  final int id;
  final String? firstName;
  final String? lastName;
  final String? profilePic;

  SenderDto({
    required this.id,
    this.firstName,
    this.lastName,
    this.profilePic,
  });

  factory SenderDto.fromJson(Map<String, dynamic> json) => SenderDto(
        id: json['id'] as int,
        firstName: json['firstName'] as String?,
        lastName: json['lastName'] as String?,
        profilePic: json['profilePic'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'profilePic': profilePic,
      };
} 