class UserProfileDto {
  final int userId;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final String? address;
  final String? bio;
  final String? gender;
  final String? profilePic;
  final String? coverPic;
  final int followersCount;
  final int followingCount;

  UserProfileDto({
    required this.userId,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.address,
    this.bio,
    this.gender,
    this.profilePic,
    this.coverPic,
    required this.followersCount,
    required this.followingCount,
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) => UserProfileDto(
        userId: json['userId'] as int,
        firstName: json['firstName'] as String?,
        lastName: json['lastName'] as String?,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        address: json['address'] as String?,
        bio: json['bio'] as String?,
        gender: json['gender'] as String?,
        profilePic: json['profilePic'] as String?,
        coverPic: json['coverPic'] as String?,
        followersCount: json['followersCount'] as int? ?? 0,
        followingCount: json['followingCount'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'address': address,
        'bio': bio,
        'gender': gender,
        'profilePic': profilePic,
        'coverPic': coverPic,
        'followersCount': followersCount,
        'followingCount': followingCount,
      };
} 