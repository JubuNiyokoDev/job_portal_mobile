import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class CreateJobUseCase
    implements Usecase<Either<DioException, Job>, Map<String, dynamic>> {
  @override
  Future<Either<DioException, Job>> call({Map<String, dynamic>? param}) async {
    if (param == null) {
      throw ArgumentError('Job data must not be null');
    }
    return sl<JobsRepository>().createJob(param);
  }
}
