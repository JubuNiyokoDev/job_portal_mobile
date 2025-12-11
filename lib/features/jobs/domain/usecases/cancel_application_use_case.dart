import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class CancelApplicationUseCase
    implements Usecase<Either<DioException, JobApplication>, String> {
  @override
  Future<Either<DioException, JobApplication>> call({String? param}) async {
    if (param == null) {
      throw ArgumentError('Application ID must not be null');
    }
    return sl<JobsRepository>().cancelApplication(param);
  }
}
