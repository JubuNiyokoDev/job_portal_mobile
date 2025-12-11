import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/features/authentication/data/models/auth_response.dart';
import 'package:job_portal_mobile/features/authentication/data/models/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';

abstract class AuthRepository {
  Future<Either<DioException, AuthResponse>> login(
    String username,
    String password,
  );
  Future<Either<DioException, AuthResponse>> signup(
    String username,
    String password,
    String passwordConfirm,
    String email, {
    bool isRecruiter,
  });
  Future<Either<DioException, AuthResponse>> refreshToken(String refreshToken);
  Future<void> logout();
  Future<Either<DioException, UserProfileEntity?>> getUserProfile();
  Future<Either<DioException, UserProfileEntity>> updateProfile(
    String username,
    UserProfileModel profileData,
  );
  Future<Either<DioException, List<UserProfileEntity>>> listUsers();
  Future<Either<DioException, UserProfileEntity>> toggleBan(String username);
  Future<Either<DioException, void>> deleteAccount(String username);
  Future<Either<DioException, UserProfileEntity>> changePassword(
    String username,
    String oldPassword,
    String newPassword,
    String confirmNewPassword,
  );
  Future<Either<DioException, String>> uploadProfilePicture(
    // Ajout
    String username,
    File imageFile,
  );
}
