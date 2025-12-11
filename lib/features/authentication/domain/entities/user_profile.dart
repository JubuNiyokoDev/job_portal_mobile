import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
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

  UserProfileEntity({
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

  UserProfileEntity copyWith({
    int? id,
    String? username,
    String? email,
    bool? isRecruiter,
    bool? isAdmin,
    String? firstName,
    String? lastName,
    String? profilePicture,
    bool? isBanned,
    String? roles,
    String? phoneNumber,
  }) {
    return UserProfileEntity(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      isRecruiter: isRecruiter ?? this.isRecruiter,
      isAdmin: isAdmin ?? this.isAdmin,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      profilePicture: profilePicture ?? this.profilePicture,
      isBanned: isBanned ?? this.isBanned,
      roles: roles ?? this.roles,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }

  factory UserProfileEntity.fromJson(Map<String, dynamic> json) {
    return UserProfileEntity(
      id: json['id'],
      username: json['username'] as String? ?? '',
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
