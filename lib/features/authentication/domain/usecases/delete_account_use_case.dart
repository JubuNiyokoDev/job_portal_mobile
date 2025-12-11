import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class DeleteAccountUseCase
    implements Usecase<Either<DioException, void>, String> {
  @override
  Future<Either<DioException, void>> call({String? param}) {
    if (param == null) {
      throw ArgumentError('Username must not be null');
    }
    return sl<AuthRepository>().deleteAccount(param);
  }
}
