import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/constants/api_urls.dart';
import 'package:job_portal_mobile/core/network/dio_client.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class JobsApiService {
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

class JobsApiServiceImpl implements JobsApiService {
  final DioClient _dioClient = sl<DioClient>();

  @override
  Future<Either<DioException, List<Job>>> getAllJobs({
    String? query,
    String? location,
    String? dateFilter,
    String? sortBy,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final queryParams = {
        if (query != null) 'q': query,
        if (location != null) 'location': location,
        if (dateFilter != null) 'date_filter': dateFilter,
        if (sortBy != null) 'sort_by': sortBy,
        'page': page.toString(),
        'size': size.toString(),
      };
      final response = await _dioClient.get(
        ApiUrls.getAllJobsUrl,
        queryParameters: queryParams,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>;
        final List<dynamic> jobsJson = data['content'] as List<dynamic>;
        final List<Job> jobs =
            jobsJson
                .map((json) => Job.fromJson(json as Map<String, dynamic>))
                .toList();
        return Right(jobs);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, List<Job>>> getMyPublishedJobs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.get(
        ApiUrls.getMyPublishedJobsUrl,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        final List<Job> jobs =
            (response.data['data'] as List)
                .map((json) => Job.fromJson(json as Map<String, dynamic>))
                .toList();
        return Right(jobs);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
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
    try {
      final queryParams = {
        'q': query ?? '',
        'location': location ?? '',
        if (minSalary != null) 'min_salary': minSalary,
        if (maxSalary != null) 'max_salary': maxSalary,
        if (dateFilter != null) 'date_filter': dateFilter,
        'page': page.toString(),
        'size': size.toString(),
      };
      print(
        'Calling API ${ApiUrls.getAvailableJobsUrl} with params: $queryParams',
      );
      final response = await _dioClient.get(
        ApiUrls.getAvailableJobsUrl,
        queryParameters: queryParams,
      );
      print(
        'API response: status=${response.statusCode}, data=${response.data}',
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic>? data =
            response.data['data'] as Map<String, dynamic>?;
        if (data == null) {
          print('Error: response.data[\'data\'] is null');
          return Left(
            DioException(
              requestOptions: response.requestOptions,
              type: DioExceptionType.badResponse,
              message: 'Invalid response: data is null',
            ),
          );
        }
        final List<dynamic> jobsJson = data['content'] as List<dynamic>? ?? [];
        print('Parsed jobsJson: $jobsJson');
        final List<Job> jobs =
            jobsJson
                .map((json) => Job.fromJson(json as Map<String, dynamic>))
                .toList();
        print(
          'Mapped ${jobs.length} jobs: ${jobs.map((j) => j.title).toList()}',
        );
        return Right(jobs);
      }
      print('Error: statusCode=${response.statusCode}');
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      print(
        'DioException in getAvailableJobs: ${e.message}, response: ${e.response?.data}',
      );
      return Left(e);
    } catch (e) {
      print('Unexpected error in getAvailableJobs: $e');
      return Left(
        DioException(
          requestOptions: RequestOptions(path: ApiUrls.getAvailableJobsUrl),
          type: DioExceptionType.unknown,
          message: 'Unexpected error: $e',
        ),
      );
    }
  }

  @override
  Future<Either<DioException, Job>> getJob(String jobId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.get(
        '${ApiUrls.getJobUrl}/$jobId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return Right(
          Job.fromJson(response.data['data'] as Map<String, dynamic>),
        );
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, Job>> createJob(
    Map<String, dynamic> jobData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.post(
        ApiUrls.createJobUrl,
        data: jobData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 201) {
        return Right(
          Job.fromJson(response.data['data'] as Map<String, dynamic>),
        );
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, Job>> updateJob(
    String jobId,
    Map<String, dynamic> jobData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.patch(
        '${ApiUrls.updateJobUrl}/$jobId',
        data: jobData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return Right(
          Job.fromJson(response.data['data'] as Map<String, dynamic>),
        );
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, void>> deleteJob(String jobId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.delete(
        '${ApiUrls.updateJobUrl}/$jobId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return const Right(null);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, void>> applyForJob(
    String jobId,
    Map<String, dynamic>? applicationData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.post(
        '${ApiUrls.applyForJobUrl}/$jobId/apply',
        data: applicationData ?? {},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 201) {
        return const Right(null);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, List<JobApplication>>> getApplications({
    String? status,
    String? query,
    String? jobId,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final queryParams = {
        if (status != null) 'status': status,
        if (query != null) 'q': query,
        if (jobId != null) 'job_id': jobId,
        'page': page.toString(),
        'size': size.toString(),
      };
      final response = await _dioClient.get(
        '${ApiUrls.getAllJobsUrl}/applications',
        queryParameters: queryParams,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic>? data =
            response.data['data'] as Map<String, dynamic>?;
        if (data == null) {
          print('Error: response.data[\'data\'] is null');
          return Left(
            DioException(
              requestOptions: response.requestOptions,
              type: DioExceptionType.badResponse,
              message: 'Invalid response: data is null',
            ),
          );
        }
        final List<dynamic> applicationsJson =
            data['content'] as List<dynamic>? ?? [];
        print('Parsed applicationsJson: $applicationsJson');
        final List<JobApplication> applications =
            applicationsJson
                .map(
                  (json) =>
                      JobApplication.fromJson(json as Map<String, dynamic>),
                )
                .toList();
        print(
          'Mapped ${applications.length} applications: ${applications.map((a) => a.id).toList()}',
        );
        return Right(applications);
      }
      print('Error: statusCode=${response.statusCode}');
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      print(
        'DioException in getApplications: ${e.message}, response: ${e.response?.data}',
      );
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, JobApplication>> getApplication(
    String applicationId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.get(
        '${ApiUrls.getAllJobsUrl}/applications/$applicationId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return Right(
          JobApplication.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, JobApplication>> updateApplicationStatus(
    String applicationId,
    int statusId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.post(
        '${ApiUrls.getAllJobsUrl}/applications/$applicationId/update-status',
        data: statusId,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return Right(
          JobApplication.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, JobApplication>> cancelApplication(
    String applicationId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.post(
        '${ApiUrls.getAllJobsUrl}/applications/$applicationId/cancel',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return Right(
          JobApplication.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<DioException, List<String>>> getDistinctLocations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) {
        return Left(
          DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
            message: 'Token not found',
          ),
        );
      }

      final response = await _dioClient.get(
        '${ApiUrls.getAllJobsUrl}/locations',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        final List<String> locations =
            (response.data['data'] as List)
                .map((item) => item as String)
                .toList();
        return Right(locations);
      }
      return Left(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      return Left(e);
    }
  }
}
