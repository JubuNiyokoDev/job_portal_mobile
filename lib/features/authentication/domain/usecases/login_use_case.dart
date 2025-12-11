import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/data/models/auth_response.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class LoginUseCase
    implements Usecase<Either<DioException, AuthResponse>, LoginParams> {
  @override
  Future<Either<DioException, AuthResponse>> call({LoginParams? param}) async {
    if (param == null) {
      throw ArgumentError('LoginParams must not be null');
    }
    return sl<AuthRepository>().login(param.username, param.password);
  }
}

class LoginParams {
  final String username;
  final String password;

  LoginParams({required this.username, required this.password});
}
