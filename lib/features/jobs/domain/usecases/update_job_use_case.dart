import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class UpdateJobUseCase
    implements Usecase<Either<DioException, Job>, UpdateJobParams> {
  @override
  Future<Either<DioException, Job>> call({UpdateJobParams? param}) async {
    if (param == null) {
      throw ArgumentError('UpdateJobParams must not be null');
    }
    return sl<JobsRepository>().updateJob(param.jobId, param.jobData);
  }
}

class UpdateJobParams {
  final String jobId;
  final Map<String, dynamic> jobData;

  UpdateJobParams({required this.jobId, required this.jobData});
}
