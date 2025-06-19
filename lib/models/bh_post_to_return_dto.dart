class BHPostToReturnDto {
  final int postId;
  final String? caption;
  final String? categoty;
  final List<String>? filesUrls;
  final int userId;
  final int likesCount;
  final int commentsCount;
  final String? date;

  BHPostToReturnDto({
    required this.postId,
    this.caption,
    this.categoty,
    this.filesUrls,
    required this.userId,
    required this.likesCount,
    required this.commentsCount,
    this.date,
  });

  factory BHPostToReturnDto.fromJson(Map<String, dynamic> json) => BHPostToReturnDto(
        postId: json['postId'] as int,
        caption: json['caption'] as String?,
        categoty: json['categoty'] as String?,
        filesUrls: (json['filesUrls'] as List?)?.map((e) => e as String).toList(),
        userId: json['userId'] as int,
        likesCount: json['likesCount'] as int? ?? 0,
        commentsCount: json['commentsCount'] as int? ?? 0,
        date: json['date'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'postId': postId,
        'caption': caption,
        'categoty': categoty,
        'filesUrls': filesUrls,
        'userId': userId,
        'likesCount': likesCount,
        'commentsCount': commentsCount,
        'date': date,
      };
} 