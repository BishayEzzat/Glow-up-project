class FollowerDto {
  final int userId;
  final String? userName;
  final String? dateOfFollowing;
  final String? profilePic;

  FollowerDto({
    required this.userId,
    this.userName,
    this.dateOfFollowing,
    this.profilePic,
  });

  factory FollowerDto.fromJson(Map<String, dynamic> json) => FollowerDto(
        userId: json['userId'] as int,
        userName: json['userName'] as String?,
        dateOfFollowing: json['dateOfFollowing'] as String?,
        profilePic: json['profilePic'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'userName': userName,
        'dateOfFollowing': dateOfFollowing,
        'profilePic': profilePic,
      };
} 