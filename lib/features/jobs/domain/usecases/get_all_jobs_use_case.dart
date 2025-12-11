import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class GetAllJobsUseCase
    implements Usecase<Either<DioException, List<Job>>, GetAllJobsParams> {
  @override
  Future<Either<DioException, List<Job>>> call({
    GetAllJobsParams? param,
  }) async {
    if (param == null) {
      throw ArgumentError('GetAllJobsParams must not be null');
    }
    return sl<JobsRepository>().getAllJobs(
      query: param.query,
      location: param.location,
      dateFilter: param.dateFilter,
      sortBy: param.sortBy,
      page: param.page,
      size: param.size,
    );
  }
}

class GetAllJobsParams {
  final String? query;
  final String? location;
  final String? dateFilter;
  final String? sortBy;
  final int page;
  final int size;

  GetAllJobsParams({
    this.query,
    this.location,
    this.dateFilter,
    this.sortBy,
    required this.page,
    required this.size,
  });
}
