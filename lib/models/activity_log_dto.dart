class ActivityLogDto {
  final int id;
  final int userId;
  final String? userName;
  final String? userProfilePic;
  final String? activityType;
  final int targetId;
  final String? createdAt;
  final String? additionalInfo;

  ActivityLogDto({
    required this.id,
    required this.userId,
    this.userName,
    this.userProfilePic,
    this.activityType,
    required this.targetId,
    this.createdAt,
    this.additionalInfo,
  });

  factory ActivityLogDto.fromJson(Map<String, dynamic> json) => ActivityLogDto(
        id: json['id'] as int,
        userId: json['userId'] as int,
        userName: json['userName'] as String?,
        userProfilePic: json['userProfilePic'] as String?,
        activityType: json['activityType'] as String?,
        targetId: json['targetId'] as int,
        createdAt: json['createdAt'] as String?,
        additionalInfo: json['additionalInfo'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userProfilePic': userProfilePic,
        'activityType': activityType,
        'targetId': targetId,
        'createdAt': createdAt,
        'additionalInfo': additionalInfo,
      };
} 