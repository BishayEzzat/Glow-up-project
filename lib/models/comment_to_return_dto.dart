class CommentToReturnDto {
  final int id;
  final String? text;
  final String? mediaUrl;
  final int postId;
  final String? createdAt;
  final int userId;
  final String? userName;
  final String? userImage;
  final int? parentCommentId;
  final List<CommentToReturnDto>? replies;
  final int? parentReplyId;

  CommentToReturnDto({
    required this.id,
    this.text,
    this.mediaUrl,
    required this.postId,
    this.createdAt,
    required this.userId,
    this.userName,
    this.userImage,
    this.parentCommentId,
    this.replies,
    this.parentReplyId,
  });

  factory CommentToReturnDto.fromJson(Map<String, dynamic> json) => CommentToReturnDto(
        id: json['id'] as int,
        text: json['text'] as String?,
        mediaUrl: json['mediaUrl'] as String?,
        postId: json['postId'] as int,
        createdAt: json['createdAt'] as String?,
        userId: json['userId'] as int,
        userName: json['userName'] as String?,
        userImage: json['userImage'] as String?,
        parentCommentId: json['parentCommentId'] as int?,
        replies: (json['replies'] as List?)?.map((e) => CommentToReturnDto.fromJson(e)).toList(),
        parentReplyId: json['parentReplyId'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'mediaUrl': mediaUrl,
        'postId': postId,
        'createdAt': createdAt,
        'userId': userId,
        'userName': userName,
        'userImage': userImage,
        'parentCommentId': parentCommentId,
        'replies': replies?.map((e) => e.toJson()).toList(),
        'parentReplyId': parentReplyId,
      };
} 