import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_portal_mobile/features/authentication/data/models/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/change_password_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/delete_account_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/get_user_profile_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/list_users_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/login_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/logout_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/refresh_token_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/signup_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/toggle_ban_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/update_profile_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/upload_profile_picture_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decode/jwt_decode.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase = sl<LoginUseCase>();
  final SignupUseCase signupUseCase = sl<SignupUseCase>();
  final LogoutUseCase logoutUseCase = sl<LogoutUseCase>();
  final RefreshTokenUseCase refreshTokenUseCase = sl<RefreshTokenUseCase>();
  final GetUserProfileUseCase getUserProfileUseCase =
      sl<GetUserProfileUseCase>();
  final UpdateProfileUseCase updateProfileUseCase = sl<UpdateProfileUseCase>();
  final ListUsersUseCase listUsersUseCase = sl<ListUsersUseCase>();
  final ToggleBanUseCase toggleBanUseCase = sl<ToggleBanUseCase>();
  final DeleteAccountUseCase deleteAccountUseCase = sl<DeleteAccountUseCase>();
  final ChangePasswordUseCase changePasswordUseCase =
      sl<ChangePasswordUseCase>();
  final UploadProfilePictureUseCase uploadProfilePictureUseCase =
      sl<UploadProfilePictureUseCase>();

  AuthCubit() : super(AuthInitial());

  Future<void> appStarted() async {
    emit(AuthLoading());
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString('access_token');
    if (accessToken != null) {
      final profileResult = await getUserProfileUseCase.call();
      profileResult.fold((error) {
        print('Failed to load profile on app start: ${error.message}');
        emit(AuthUnauthenticated());
      }, (profile) => emit(AuthAuthenticated(profile)));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> login(String username, String password) async {
    emit(AuthLoading());
    final result = await loginUseCase.call(
      param: LoginParams(username: username, password: password),
    );
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ?? 'Login failed';
        emit(AuthError(errorMessage));
        emit(AuthUnauthenticated());
      },
      (authResponse) async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', authResponse.accessToken);
        await prefs.setString('refreshToken', authResponse.refreshToken);
        final profileResult = await getUserProfileUseCase.call();
        profileResult.fold((error) {
          final errorMessage =
              error.response?.data['message']?.toString() ??
              error.message?.toString() ??
              'Failed to retrieve profile';
          emit(AuthError(errorMessage));
          emit(AuthUnauthenticated());
        }, (profile) => emit(AuthAuthenticated(profile)));
      },
    );
  }

  Future<void> signup(
    String username,
    String password,
    String passwordConfirm,
    String email, {
    bool isRecruiter = false,
  }) async {
    emit(AuthLoading());
    final result = await signupUseCase.call(
      param: SignupParams(
        username: username,
        password: password,
        passwordConfirm: passwordConfirm,
        email: email,
        isRecruiter: isRecruiter,
      ),
    );
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.error?.toString() ??
            'Signup failed';
        emit(AuthError(errorMessage));
        emit(AuthUnauthenticated());
      },
      (authResponse) async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', authResponse.accessToken);
        await prefs.setString('refreshToken', authResponse.refreshToken);
        final profileResult = await getUserProfileUseCase.call();
        profileResult.fold((error) {
          final errorMessage =
              error.response?.data['message']?.toString() ??
              error.message?.toString() ??
              'Failed to retrieve profile';
          emit(AuthError(errorMessage));
          emit(AuthUnauthenticated());
        }, (profile) => emit(AuthAuthenticated(profile)));
      },
    );
  }

  Future<void> refreshToken() async {
    final currentProfile =
        state is AuthAuthenticated
            ? (state as AuthAuthenticated).userProfile
            : null;
    emit(AuthLoading());
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refreshToken');
    if (refreshToken == null || refreshToken.isEmpty) {
      print('No refresh token available');
      emit(AuthUnauthenticated());
      return;
    }
    final result = await refreshTokenUseCase.call(param: refreshToken);
    result.fold(
      (error) {
        print('Refresh token failed: ${error.message}');
        emit(
          AuthError(
            error.response?.data['message']?.toString() ??
                error.error?.toString() ??
                'Refresh failed',
          ),
        );
        emit(AuthUnauthenticated());
        prefs.remove('access_token');
        prefs.remove('refreshToken');
      },
      (authResponse) async {
        print(
          'Refresh successful, new access token: ${authResponse.accessToken}',
        );
        await prefs.setString('access_token', authResponse.accessToken);
        await prefs.setString('refreshToken', authResponse.refreshToken);
        final profileResult = await getUserProfileUseCase.call();
        profileResult.fold((error) {
          print('Failed to retrieve profile after refresh: ${error.message}');
          emit(
            AuthError(
              error.response?.data['message']?.toString() ??
                  error.message?.toString() ??
                  'Failed to retrieve profile',
            ),
          );
          emit(AuthUnauthenticated());
        }, (profile) => emit(AuthAuthenticated(profile)));
      },
    );
  }

  Future<void> logout() async {
    emit(AuthLoading());
    await logoutUseCase.call();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refreshToken');
    emit(AuthUnauthenticated());
  }

  Future<void> uploadProfilePicture(String username, File imageFile) async {
    final currentProfile =
        state is AuthAuthenticated
            ? (state as AuthAuthenticated).userProfile
            : null;
    emit(AuthLoading());
    final result = await uploadProfilePictureUseCase.call(
      param: UploadProfilePictureParams(
        username: username,
        imageFile: imageFile,
      ),
    );
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ?? 'Upload failed';
        emit(AuthError(errorMessage));
        emit(AuthAuthenticated(currentProfile));
      },
      (imageUrl) {
        final updatedProfile = currentProfile!.copyWith(
          profilePicture: imageUrl,
        );
        emit(AuthAuthenticated(updatedProfile));
      },
    );
  }

  Future<void> updateProfile(
    String username,
    UserProfileEntity profileData,
  ) async {
    final currentProfile =
        state is AuthAuthenticated
            ? (state as AuthAuthenticated).userProfile
            : null;
    emit(AuthLoading());
    final model = UserProfileModel(
      id: profileData.id,
      username: profileData.username,
      email: profileData.email,
      isRecruiter: profileData.isRecruiter,
      firstName: profileData.firstName,
      lastName: profileData.lastName,
      profilePicture: profileData.profilePicture,
      phoneNumber: profileData.phoneNumber,
      isAdmin: profileData.isAdmin,
    );
    final result = await updateProfileUseCase.call(
      param: UpdateProfileParams(username: username, profileData: model),
    );
    result.fold((error) {
      final errorMessage =
          error.response?.data['message']?.toString() ?? 'Update failed';
      emit(AuthError(errorMessage));
      emit(AuthAuthenticated(currentProfile));
    }, (updatedProfile) => emit(AuthAuthenticated(updatedProfile)));
  }

  Future<void> listUsers() async {
    final currentProfile =
        state is AuthAuthenticated
            ? (state as AuthAuthenticated).userProfile
            : null;
    emit(AuthLoading());
    final result = await listUsersUseCase.call();
    result.fold((error) {
      final errorMessage =
          error.response?.data['message']?.toString() ?? 'Failed to list users';
      emit(AuthError(errorMessage));
      emit(AuthAuthenticated(currentProfile));
    }, (users) => emit(AuthAuthenticatedWithUsers(users)));
  }

  Future<void> toggleBan(String username) async {
    final currentProfile =
        state is AuthAuthenticated
            ? (state as AuthAuthenticated).userProfile
            : null;
    emit(AuthLoading());
    final result = await toggleBanUseCase.call(param: username);
    result.fold((error) {
      final errorMessage =
          error.response?.data['message']?.toString() ?? 'Failed to toggle ban';
      emit(AuthError(errorMessage));
      emit(AuthAuthenticated(currentProfile));
    }, (user) => emit(AuthAuthenticated(user)));
  }

  Future<void> deleteAccount(String username) async {
    emit(AuthLoading());
    final result = await deleteAccountUseCase.call(param: username);
    result.fold((error) {
      final errorMessage =
          error.response?.data['message']?.toString() ??
          'Failed to delete account';
      emit(AuthError(errorMessage));
      emit(AuthUnauthenticated());
    }, (_) => emit(AuthUnauthenticated()));
  }

  Future<void> changePassword(
    String username,
    String oldPassword,
    String newPassword,
    String confirmNewPassword,
  ) async {
    final currentProfile =
        state is AuthAuthenticated
            ? (state as AuthAuthenticated).userProfile
            : null;
    emit(AuthLoading());
    final result = await changePasswordUseCase.call(
      param: ChangePasswordParams(
        username: username,
        oldPassword: oldPassword,
        newPassword: newPassword,
        confirmNewPassword: confirmNewPassword,
      ),
    );
    result.fold((error) {
      final errorMessage =
          error.response?.data['message']?.toString() ??
          'Failed to change password';
      emit(AuthError(errorMessage));
      emit(AuthAuthenticated(currentProfile));
    }, (user) => emit(AuthAuthenticated(user)));
  }

  String _extractUsernameFromToken(String token) {
    try {
      final payload = Jwt.parseJwt(token);
      return payload['sub'] as String;
    } catch (e) {
      return 'me';
    }
  }
}
