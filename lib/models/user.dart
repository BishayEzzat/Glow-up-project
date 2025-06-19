class UserDto {
  final int userId;
  final String? userName;
  final String? email;
  final String? token;

  UserDto({
    required this.userId,
    this.userName,
    this.email,
    this.token,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
        userId: json['userId'] as int,
        userName: json['userName'] as String?,
        email: json['email'] as String?,
        token: json['token'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'userName': userName,
        'email': email,
        'token': token,
      };
} 