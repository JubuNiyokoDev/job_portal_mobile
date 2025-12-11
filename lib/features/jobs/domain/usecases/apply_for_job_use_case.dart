import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class ApplyForJobUseCase
    implements Usecase<Either<DioException, void>, ApplyForJobParams> {
  @override
  Future<Either<DioException, void>> call({ApplyForJobParams? param}) async {
    if (param == null) {
      throw ArgumentError('ApplyForJobParams must not be null');
    }
    return sl<JobsRepository>().applyForJob(param.jobId, param.applicationData);
  }
}

class ApplyForJobParams {
  final String jobId;
  final Map<String, dynamic>? applicationData;

  ApplyForJobParams({required this.jobId, this.applicationData});
}
