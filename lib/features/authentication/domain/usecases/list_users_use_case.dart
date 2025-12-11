import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/domain/entities/user_profile.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class ListUsersUseCase
    implements
        Usecase<Either<DioException, List<UserProfileEntity>>, NoParams> {
  @override
  Future<Either<DioException, List<UserProfileEntity>>> call({
    NoParams? param,
  }) {
    return sl<AuthRepository>().listUsers();
  }
}

class NoParams {}
