import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/constants/api_urls.dart';
import 'package:job_portal_mobile/core/network/dio_client.dart';
import 'package:job_portal_mobile/features/authentication/data/models/auth_response.dart';
import 'package:job_portal_mobile/features/authentication/data/models/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class AuthApiService {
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
    String username,
    File imageFile,
  );
}

class AuthApiServiceImpl implements AuthApiService {
  final DioClient _dioClient = sl<DioClient>();

  @override
  Future<Either<DioException, AuthResponse>> login(
    String username,
    String password,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiUrls.loginUrl,
        data: {'username': username, 'password': password},
      );
      print('Login response: ${response.statusCode}, Data: ${response.data}');
      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', authResponse.accessToken);
        await prefs.setString('refreshToken', authResponse.refreshToken);
        print(
          'Saved tokens: access=${authResponse.accessToken}, refresh=${authResponse.refreshToken}',
        );
        return Right(authResponse);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Login failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print('Login error: ${e.message}, Status: ${e.response?.statusCode}');
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, AuthResponse>> signup(
    String username,
    String password,
    String passwordConfirm,
    String email, {
    bool isRecruiter = false,
  }) async {
    try {
      if (!_isValidEmail(email)) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ApiUrls.signupUrl),
            error: 'Invalid email format',
            type: DioExceptionType.badResponse,
          ),
        );
      }
      if (password != passwordConfirm) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ApiUrls.signupUrl),
            error: 'Passwords do not match',
            type: DioExceptionType.badResponse,
          ),
        );
      }

      final response = await _dioClient.post(
        ApiUrls.signupUrl,
        data: {
          'username': username,
          'password': password,
          'passwordConfirm': passwordConfirm,
          'email': email,
          'isRecruiter': isRecruiter,
        },
      );
      print('Signup response: ${response.statusCode}, Data: ${response.data}');
      if (response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(response.data);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', authResponse.accessToken);
        await prefs.setString('refreshToken', authResponse.refreshToken);
        print(
          'Saved tokens: access=${authResponse.accessToken}, refresh=${authResponse.refreshToken}',
        );
        return Right(authResponse);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'Signup failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print('Signup error: ${e.message}, Status: ${e.response?.statusCode}');
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, AuthResponse>> refreshToken(
    String refreshToken,
  ) async {
    try {
      if (refreshToken.isEmpty) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ApiUrls.refreshUrl),
            error: 'Refresh token is empty',
            type: DioExceptionType.badResponse,
          ),
        );
      }

      final response = await _dioClient.post(
        ApiUrls.refreshUrl,
        data: {'refreshToken': refreshToken},
      );
      print('Refresh response: ${response.statusCode}, Data: ${response.data}');
      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', authResponse.accessToken);
        await prefs.setString('refreshToken', authResponse.refreshToken);
        print(
          'Saved new tokens: access=${authResponse.accessToken}, refresh=${authResponse.refreshToken}',
        );
        return Right(authResponse);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'Refresh failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print('Refresh error: ${e.message}, Status: ${e.response?.statusCode}');
      return Left(e);
    }
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refreshToken');
    print('Logged out, tokens cleared');
  }

  @override
  Future<Either<DioException, UserProfileEntity?>> getUserProfile() async {
    try {
      final response = await _dioClient.get(ApiUrls.getUserProfileUrl);
      print(
        'Get profile response: ${response.statusCode}, Data: ${response.data}',
      );
      if (response.statusCode == 200) {
        final profileData = response.data['data'];
        if (profileData == null) return const Right(null);
        final profileModel = UserProfileModel.fromJson(profileData);
        return Right(profileModel.toEntity());
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'Profile fetch failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print(
        'Get profile error: ${e.message}, Status: ${e.response?.statusCode}',
      );
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, UserProfileEntity>> updateProfile(
    String username,
    UserProfileModel profileData,
  ) async {
    try {
      final response = await _dioClient.patch(
        '${ApiUrls.accountsBaseUrl}/$username/update',
        data: profileData.toJson(),
      );
      print(
        'Update profile response: ${response.statusCode}, Data: ${response.data}',
      );
      if (response.statusCode == 200) {
        final updatedProfile = UserProfileModel.fromJson(response.data['data']);
        return Right(updatedProfile.toEntity());
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'Profile update failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print(
        'Update profile error: ${e.message}, Status: ${e.response?.statusCode}',
      );
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, List<UserProfileEntity>>> listUsers() async {
    try {
      final response = await _dioClient.get(ApiUrls.listUsersUrl);
      print(
        'List users response: ${response.statusCode}, Data: ${response.data}',
      );
      if (response.statusCode == 200) {
        final List<dynamic> usersData = response.data['data'];
        final users =
            usersData
                .map(
                  (userData) => UserProfileModel.fromJson(userData).toEntity(),
                )
                .toList();
        return Right(users);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'List users failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print(
        'List users error: ${e.message}, Status: ${e.response?.statusCode}',
      );
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, UserProfileEntity>> toggleBan(
    String username,
  ) async {
    try {
      final response = await _dioClient.patch(
        '${ApiUrls.accountsBaseUrl}/$username/toggle-ban',
      );
      print(
        'Toggle ban response: ${response.statusCode}, Data: ${response.data}',
      );
      if (response.statusCode == 200) {
        final userData = response.data['data'];
        final userProfile = UserProfileModel.fromJson(userData).toEntity();
        return Right(userProfile);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'Toggle ban failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print(
        'Toggle ban error: ${e.message}, Status: ${e.response?.statusCode}',
      );
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, void>> deleteAccount(String username) async {
    try {
      final response = await _dioClient.delete(
        '${ApiUrls.accountsBaseUrl}/$username/delete',
      );
      print(
        'Delete account response: ${response.statusCode}, Data: ${response.data}',
      );
      if (response.statusCode == 200) {
        return const Right(null);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'Delete account failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print(
        'Delete account error: ${e.message}, Status: ${e.response?.statusCode}',
      );
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, UserProfileEntity>> changePassword(
    String username,
    String oldPassword,
    String newPassword,
    String confirmNewPassword,
  ) async {
    try {
      final response = await _dioClient.patch(
        '${ApiUrls.accountsBaseUrl}/$username/password/change',
        data: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
          'confirmNewPassword': confirmNewPassword,
        },
      );
      print(
        'Change password response: ${response.statusCode}, Data: ${response.data}',
      );
      if (response.statusCode == 200) {
        final userData = response.data['data'];
        final userProfile = UserProfileModel.fromJson(userData).toEntity();
        return Right(userProfile);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'Change password failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print(
        'Change password error: ${e.message}, Status: ${e.response?.statusCode}',
      );
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, String>> uploadProfilePicture(
    String username,
    File imageFile,
  ) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'profile_${username}.jpg',
        ),
      });

      final response = await _dioClient.patch(
        '${ApiUrls.accountsBaseUrl}/$username/upload-profile-picture',
        data: formData,
      );
      print(
        'Upload picture response: ${response.statusCode}, Data: ${response.data}',
      );
      if (response.statusCode == 200) {
        final imageUrl = response.data['data']['url'] as String;
        return Right(imageUrl);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              'Upload picture failed: ${response.data['message'] ?? 'Unknown error'}',
        ),
      );
    } on DioException catch (e) {
      print(
        'Upload picture error: ${e.message}, Status: ${e.response?.statusCode}',
      );
      return Left(e);
    }
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }
}
