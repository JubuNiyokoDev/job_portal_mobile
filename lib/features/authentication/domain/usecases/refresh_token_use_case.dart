import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/data/models/auth_response.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class RefreshTokenUseCase
    implements Usecase<Either<DioException, AuthResponse>, String> {
  @override
  Future<Either<DioException, AuthResponse>> call({String? param}) async {
    if (param == null) {
      throw ArgumentError('Refresh token must not be null');
    }
    return sl<AuthRepository>().refreshToken(param);
  }
}
