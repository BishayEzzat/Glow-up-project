class UserReturnDto {
  final int userId;
  final String? userName;
  final String? email;
  final String? profilePic;
  final bool? isFollowing;

  UserReturnDto({
    required this.userId,
    this.userName,
    this.email,
    this.profilePic,
    this.isFollowing,
  });

  factory UserReturnDto.fromJson(Map<String, dynamic> json) => UserReturnDto(
        userId: json['userId'] as int,
        userName: json['userName'] as String?,
        email: json['email'] as String?,
        profilePic: json['profilePic'] as String?,
        isFollowing: json['isFollowing'] as bool?,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'userName': userName,
        'email': email,
        'profilePic': profilePic,
        'isFollowing': isFollowing,
      };
} 