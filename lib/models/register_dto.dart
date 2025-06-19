class RegisterDto {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? gender;
  final String? password;

  RegisterDto({
    this.firstName,
    this.lastName,
    this.email,
    this.gender,
    this.password,
  });

  factory RegisterDto.fromJson(Map<String, dynamic> json) => RegisterDto(
        firstName: json['firstName'] as String?,
        lastName: json['lastName'] as String?,
        email: json['email'] as String?,
        gender: json['gender'] as String?,
        password: json['password'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'gender': gender,
        'password': password,
      };
} 