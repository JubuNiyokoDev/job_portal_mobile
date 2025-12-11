import 'package:equatable/equatable.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';

class UserProfileModel extends Equatable {
  final int id;
  final String username;
  final String? email;
  final bool isRecruiter;
  final bool isAdmin;
  final String? firstName;
  final String? lastName;
  final String? profilePicture;
  final bool? isBanned;
  final String? roles;
  final String? phoneNumber;

  const UserProfileModel({
    required this.id,
    required this.username,
    this.email,
    required this.isRecruiter,
    required this.isAdmin,
    this.firstName,
    this.lastName,
    this.profilePicture,
    this.isBanned,
    this.roles,
    this.phoneNumber,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'],
      username: json['username'] as String,
      email: json['email'] as String?,
      isRecruiter: json['isRecruiter'] as bool? ?? false,
      isAdmin: json['isAdmin'] as bool? ?? false,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      profilePicture: json['profilePicture'] as String?,
      isBanned: json['isBanned'] as bool?,
      roles: json['roles'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'isRecruiter': isRecruiter,
      'isAdmin': isAdmin,
      'firstName': firstName,
      'lastName': lastName,
      'profilePicture': profilePicture,
      'isBanned': isBanned,
      'roles': roles,
      'phoneNumber': phoneNumber,
    };
  }

  UserProfileEntity toEntity() {
    return UserProfileEntity(
      id: id,
      username: username,
      email: email,
      isRecruiter: isRecruiter,
      isAdmin: isAdmin,
      firstName: firstName,
      lastName: lastName,
      profilePicture: profilePicture,
      isBanned: isBanned,
      roles: roles,
      phoneNumber: phoneNumber,
    );
  }

  @override
  List<Object?> get props => [
    id,
    username,
    email,
    isRecruiter,
    isAdmin,
    firstName,
    lastName,
    profilePicture,
    isBanned,
    roles,
    phoneNumber,
  ];
}
