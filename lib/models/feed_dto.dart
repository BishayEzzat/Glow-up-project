const String kBaseUrl = 'https://glowup.runasp.net';

String fullImageUrl(String? url) {
  if (url == null || url.isEmpty) return '';
  if (url.startsWith('http')) return url;
  if (url.startsWith('/')) return kBaseUrl + url;
  return '$kBaseUrl/$url';
}

class FeedDto {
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

  FeedDto({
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

  FeedDto copyWith({
    int? postId,
    String? caption,
    List<String>? filesUrls,
    int? userId,
    String? userName,
    String? userImage,
    int? reactionsCount,
    int? commentsCount,
    int? sharesCount,
    bool? isShared,
    String? date,
    String? postType,
  }) {
    return FeedDto(
      postId: postId ?? this.postId,
      caption: caption ?? this.caption,
      filesUrls: filesUrls ?? this.filesUrls,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
      reactionsCount: reactionsCount ?? this.reactionsCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      isShared: isShared ?? this.isShared,
      date: date ?? this.date,
      postType: postType ?? this.postType,
    );
  }

  factory FeedDto.fromJson(Map<String, dynamic> json) =>
      FeedDto(
        postId: json['postId'] as int,
        caption: json['caption'] as String?,
        filesUrls: (json['filesUrls'] as List?)
            ?.map((e) => fullImageUrl(e as String?))
            .toList(),
        userId: json['userId'] is int ? json['userId'] : int.parse(json['userId'].toString()),
        userName: json['userName'] as String?,
        userImage: fullImageUrl(json['userImage'] as String?),
        reactionsCount: json['reactionsCount'] as int? ?? 0,
        commentsCount: json['commentsCount'] as int? ?? 0,
        sharesCount: json['sharesCount'] as int? ?? 0,
        isShared: json['isShared'] as bool? ?? false,
        date: json['date'] as String?,
        postType: json['postType'] as String?,
      );

  Map<String, dynamic> toJson() =>
      {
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
        'date': date
      };
}