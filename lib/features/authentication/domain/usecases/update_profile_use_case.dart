import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/data/models/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class UpdateProfileUseCase
    implements
        Usecase<Either<DioException, UserProfileEntity>, UpdateProfileParams> {
  @override
  Future<Either<DioException, UserProfileEntity>> call({
    UpdateProfileParams? param,
  }) {
    if (param == null) {
      throw ArgumentError('UpdateProfileParams must not be null');
    }
    return sl<AuthRepository>().updateProfile(
      param.username,
      param.profileData,
    );
  }
}

class UpdateProfileParams {
  final String username;
  final UserProfileModel profileData;

  UpdateProfileParams({required this.username, required this.profileData});
}
