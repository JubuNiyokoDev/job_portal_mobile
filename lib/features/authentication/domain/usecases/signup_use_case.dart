import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/data/models/auth_response.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class SignupUseCase
    implements Usecase<Either<DioException, AuthResponse>, SignupParams> {
  @override
  Future<Either<DioException, AuthResponse>> call({SignupParams? param}) async {
    if (param == null) {
      throw ArgumentError('SignupParams must not be null');
    }
    return sl<AuthRepository>().signup(
      param.username,
      param.password,
      param.passwordConfirm,
      param.email,
      isRecruiter: param.isRecruiter,
    );
  }
}

class SignupParams {
  final String username;
  final String password;
  final String passwordConfirm;
  final String email;
  final bool isRecruiter;

  SignupParams({
    required this.username,
    required this.password,
    required this.passwordConfirm,
    required this.email,
    this.isRecruiter = false,
  });
}
