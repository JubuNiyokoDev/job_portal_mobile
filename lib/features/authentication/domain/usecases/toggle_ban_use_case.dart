import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class ToggleBanUseCase
    implements Usecase<Either<DioException, UserProfileEntity>, String> {
  @override
  Future<Either<DioException, UserProfileEntity>> call({String? param}) {
    if (param == null) {
      throw ArgumentError('Username must not be null');
    }
    return sl<AuthRepository>().toggleBan(param);
  }
}
