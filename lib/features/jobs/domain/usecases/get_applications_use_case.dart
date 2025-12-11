import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class GetApplicationsUseCase
    implements
        Usecase<
          Either<DioException, List<JobApplication>>,
          GetApplicationsParams
        > {
  @override
  Future<Either<DioException, List<JobApplication>>> call({
    GetApplicationsParams? param,
  }) async {
    if (param == null) {
      throw ArgumentError('GetApplicationsParams must not be null');
    }
    return sl<JobsRepository>().getApplications(
      status: param.status,
      query: param.query,
      jobId: param.jobId,
      page: param.page,
      size: param.size,
    );
  }
}

class GetApplicationsParams {
  final String? status;
  final String? query;
  final String? jobId;
  final int page;
  final int size;

  GetApplicationsParams({
    this.status,
    this.query,
    this.jobId,
    required this.page,
    required this.size,
  });
}
