class BHCommentToReturnDto {
  final int commentId;
  final int userId;
  final int postId;
  final String? text;
  final int voteCount;

  BHCommentToReturnDto({
    required this.commentId,
    required this.userId,
    required this.postId,
    this.text,
    required this.voteCount,
  });

  factory BHCommentToReturnDto.fromJson(Map<String, dynamic> json) => BHCommentToReturnDto(
        commentId: json['commentId'] as int,
        userId: json['userId'] as int,
        postId: json['postId'] as int,
        text: json['text'] as String?,
        voteCount: json['voteCount'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'commentId': commentId,
        'userId': userId,
        'postId': postId,
        'text': text,
        'voteCount': voteCount,
      };
} 