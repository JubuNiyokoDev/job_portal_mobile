import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/features/jobs/data/data_sources/jobs_api_service.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class JobsRepositoryImpl implements JobsRepository {
  final JobsApiService _jobsApiService = sl<JobsApiService>();

  @override
  Future<Either<DioException, List<Job>>> getAllJobs({
    String? query,
    String? location,
    String? dateFilter,
    String? sortBy,
    int page = 0,
    int size = 10,
  }) async {
    return await _jobsApiService.getAllJobs(
      query: query,
      location: location,
      dateFilter: dateFilter,
      sortBy: sortBy,
      page: page,
      size: size,
    );
  }

  @override
  Future<Either<DioException, List<Job>>> getMyPublishedJobs() async {
    return await _jobsApiService.getMyPublishedJobs();
  }

  @override
  Future<Either<DioException, List<Job>>> getAvailableJobs({
    String? query,
    String? location,
    String? minSalary,
    String? maxSalary,
    String? dateFilter,
    int page = 0,
    int size = 10,
  }) async {
    return await _jobsApiService.getAvailableJobs(
      query: query,
      location: location,
      minSalary: minSalary,
      maxSalary: maxSalary,
      dateFilter: dateFilter,
      page: page,
      size: size,
    );
  }

  @override
  Future<Either<DioException, Job>> getJob(String jobId) async {
    return await _jobsApiService.getJob(jobId);
  }

  @override
  Future<Either<DioException, Job>> createJob(
    Map<String, dynamic> jobData,
  ) async {
    return await _jobsApiService.createJob(jobData);
  }

  @override
  Future<Either<DioException, Job>> updateJob(
    String jobId,
    Map<String, dynamic> jobData,
  ) async {
    return await _jobsApiService.updateJob(jobId, jobData);
  }

  @override
  Future<Either<DioException, void>> deleteJob(String jobId) async {
    return await _jobsApiService.deleteJob(jobId);
  }

  @override
  Future<Either<DioException, void>> applyForJob(
    String jobId,
    Map<String, dynamic>? applicationData,
  ) async {
    return await _jobsApiService.applyForJob(jobId, applicationData);
  }

  @override
  Future<Either<DioException, List<JobApplication>>> getApplications({
    String? status,
    String? query,
    String? jobId,
    int page = 0,
    int size = 10,
  }) async {
    return await _jobsApiService.getApplications(
      status: status,
      query: query,
      jobId: jobId,
      page: page,
      size: size,
    );
  }

  @override
  Future<Either<DioException, JobApplication>> getApplication(
    String applicationId,
  ) async {
    return await _jobsApiService.getApplication(applicationId);
  }

  @override
  Future<Either<DioException, JobApplication>> updateApplicationStatus(
    String applicationId,
    int statusId,
  ) async {
    return await _jobsApiService.updateApplicationStatus(
      applicationId,
      statusId,
    );
  }

  @override
  Future<Either<DioException, JobApplication>> cancelApplication(
    String applicationId,
  ) async {
    return await _jobsApiService.cancelApplication(applicationId);
  }

  @override
  Future<Either<DioException, List<String>>> getDistinctLocations() async {
    return await _jobsApiService.getDistinctLocations();
  }
}
