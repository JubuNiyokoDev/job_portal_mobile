import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class ChangePasswordUseCase
    implements
        Usecase<Either<DioException, UserProfileEntity>, ChangePasswordParams> {
  @override
  Future<Either<DioException, UserProfileEntity>> call({
    ChangePasswordParams? param,
  }) {
    if (param == null) {
      throw ArgumentError('ChangePasswordParams must not be null');
    }
    return sl<AuthRepository>().changePassword(
      param.username,
      param.oldPassword,
      param.newPassword,
      param.confirmNewPassword,
    );
  }
}

class ChangePasswordParams {
  final String username;
  final String oldPassword;
  final String newPassword;
  final String confirmNewPassword;

  ChangePasswordParams({
    required this.username,
    required this.oldPassword,
    required this.newPassword,
    required this.confirmNewPassword,
  });
}
