import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';

abstract class JobsRepository {
  Future<Either<DioException, List<Job>>> getAllJobs({
    String? query,
    String? location,
    String? dateFilter,
    String? sortBy,
    int page,
    int size,
  });

  Future<Either<DioException, List<Job>>> getMyPublishedJobs();

  Future<Either<DioException, List<Job>>> getAvailableJobs({
    String? query,
    String? location,
    String? minSalary,
    String? maxSalary,
    String? dateFilter,
    int page,
    int size,
  });

  Future<Either<DioException, Job>> getJob(String jobId);

  Future<Either<DioException, Job>> createJob(Map<String, dynamic> jobData);

  Future<Either<DioException, Job>> updateJob(
    String jobId,
    Map<String, dynamic> jobData,
  );

  Future<Either<DioException, void>> deleteJob(String jobId);

  Future<Either<DioException, void>> applyForJob(
    String jobId,
    Map<String, dynamic>? applicationData,
  );

  Future<Either<DioException, List<JobApplication>>> getApplications({
    String? status,
    String? query,
    String? jobId,
    int page,
    int size,
  });

  Future<Either<DioException, JobApplication>> getApplication(
    String applicationId,
  );

  Future<Either<DioException, JobApplication>> updateApplicationStatus(
    String applicationId,
    int statusId,
  );

  Future<Either<DioException, JobApplication>> cancelApplication(
    String applicationId,
  );

  Future<Either<DioException, List<String>>> getDistinctLocations();
}
