import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class GetJobUseCase implements Usecase<Either<DioException, Job>, String> {
  @override
  Future<Either<DioException, Job>> call({String? param}) async {
    if (param == null) {
      throw ArgumentError('Job ID must not be null');
    }
    return sl<JobsRepository>().getJob(param);
  }
}
