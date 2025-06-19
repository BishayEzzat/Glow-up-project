class PostToReturnDto {
  final int postId;
  final String? caption;
  final List<String>? filesUrls;
  final int userId;
  final String? userName;
  final String? userImage;
  final int reactionsCount;
  final int commentsCount;
  final int sharesCount;
  final bool isShared;
  final String? date;
  final String? postType;

  PostToReturnDto({
    required this.postId,
    this.caption,
    this.filesUrls,
    required this.userId,
    this.userName,
    this.userImage,
    required this.reactionsCount,
    required this.commentsCount,
    required this.sharesCount,
    required this.isShared,
    this.date,
    this.postType,
  });

  factory PostToReturnDto.fromJson(Map<String, dynamic> json) => PostToReturnDto(
        postId: json['postId'] as int,
        caption: json['caption'] as String?,
        filesUrls: (json['filesUrls'] as List?)?.map((e) => e as String).toList(),
        userId: json['userId'] as int,
        userName: json['userName'] as String?,
        userImage: json['userImage'] as String?,
        reactionsCount: json['reactionsCount'] as int? ?? 0,
        commentsCount: json['commentsCount'] as int? ?? 0,
        sharesCount: json['sharesCount'] as int? ?? 0,
        isShared: json['isShared'] as bool? ?? false,
        date: json['date'] as String?,
        postType: json['postType'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'postId': postId,
        'caption': caption,
        'filesUrls': filesUrls,
        'userId': userId,
        'userName': userName,
        'userImage': userImage,
        'reactionsCount': reactionsCount,
        'commentsCount': commentsCount,
        'sharesCount': sharesCount,
        'isShared': isShared,
        'date': date,
        'postType': postType,
      };
} 