import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class GetMyPublishedJobsUseCase
    implements Usecase<Either<DioException, List<Job>>, void> {
  @override
  Future<Either<DioException, List<Job>>> call({void param}) async {
    return sl<JobsRepository>().getMyPublishedJobs();
  }
}
