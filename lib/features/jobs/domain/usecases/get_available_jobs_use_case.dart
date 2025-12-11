import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class GetAvailableJobsUseCase
    implements
        Usecase<Either<DioException, List<Job>>, GetAvailableJobsParams> {
  @override
  Future<Either<DioException, List<Job>>> call({
    GetAvailableJobsParams? param,
  }) async {
    if (param == null) {
      throw ArgumentError('GetAvailableJobsParams must not be null');
    }
    return sl<JobsRepository>().getAvailableJobs(
      query: param.query,
      location: param.location,
      minSalary: param.minSalary,
      maxSalary: param.maxSalary,
      dateFilter: param.dateFilter,
      page: param.page,
      size: param.size,
    );
  }
}

class GetAvailableJobsParams {
  final String? query;
  final String? location;
  final String? minSalary;
  final String? maxSalary;
  final String? dateFilter;
  final int page;
  final int size;

  GetAvailableJobsParams({
    this.query,
    this.location,
    this.minSalary,
    this.maxSalary,
    this.dateFilter,
    required this.page,
    required this.size,
  });
}
