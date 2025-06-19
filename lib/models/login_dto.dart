class LoginDto {
  final String? email;
  final String? password;

  LoginDto({this.email, this.password});

  factory LoginDto.fromJson(Map<String, dynamic> json) => LoginDto(
        email: json['email'] as String?,
        password: json['password'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
} 