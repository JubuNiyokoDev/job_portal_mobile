import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/features/authentication/data/data_sources/auth_api_service.dart';
import 'package:job_portal_mobile/features/authentication/data/models/auth_response.dart';
import 'package:job_portal_mobile/features/authentication/data/models/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _authApiService = sl<AuthApiService>();

  @override
  Future<Either<DioException, AuthResponse>> login(
    String username,
    String password,
  ) async {
    return await _authApiService.login(username, password);
  }

  @override
  Future<Either<DioException, AuthResponse>> signup(
    String username,
    String password,
    String passwordConfirm,
    String email, {
    bool isRecruiter = false,
  }) async {
    return await _authApiService.signup(
      username,
      password,
      passwordConfirm,
      email,
      isRecruiter: isRecruiter,
    );
  }

  @override
  Future<Either<DioException, AuthResponse>> refreshToken(
    String refreshToken,
  ) async {
    return await _authApiService.refreshToken(refreshToken);
  }

  @override
  Future<void> logout() async {
    return await _authApiService.logout();
  }

  @override
  Future<Either<DioException, UserProfileEntity?>> getUserProfile() async {
    return await _authApiService.getUserProfile();
  }

  @override
  Future<Either<DioException, UserProfileEntity>> updateProfile(
    String username,
    UserProfileModel profileData,
  ) async {
    return await _authApiService.updateProfile(username, profileData);
  }

  @override
  Future<Either<DioException, List<UserProfileEntity>>> listUsers() async {
    return await _authApiService.listUsers();
  }

  @override
  Future<Either<DioException, UserProfileEntity>> toggleBan(
    String username,
  ) async {
    return await _authApiService.toggleBan(username);
  }

  @override
  Future<Either<DioException, void>> deleteAccount(String username) async {
    return await _authApiService.deleteAccount(username);
  }

  @override
  Future<Either<DioException, UserProfileEntity>> changePassword(
    String username,
    String oldPassword,
    String newPassword,
    String confirmNewPassword,
  ) async {
    return await _authApiService.changePassword(
      username,
      oldPassword,
      newPassword,
      confirmNewPassword,
    );
  }

  @override
  Future<Either<DioException, String>> uploadProfilePicture(
    String username,
    File imageFile,
  ) async {
    return await _authApiService.uploadProfilePicture(username, imageFile);
  }
}
