import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/apply_for_job_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/cancel_application_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/create_job_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/delete_job_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/get_all_jobs_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/get_application_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/get_applications_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/get_available_jobs_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/get_distinct_locations_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/get_job_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/get_my_published_jobs_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/update_application_status_use_case.dart';
import 'package:job_portal_mobile/features/jobs/domain/usecases/update_job_use_case.dart';
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_state.dart';
import 'package:job_portal_mobile/service_locator.dart';

class JobsCubit extends Cubit<JobsState> {
  final GetAllJobsUseCase getAllJobsUseCase = sl<GetAllJobsUseCase>();
  final GetMyPublishedJobsUseCase getMyPublishedJobsUseCase =
      sl<GetMyPublishedJobsUseCase>();
  final GetAvailableJobsUseCase getAvailableJobsUseCase =
      sl<GetAvailableJobsUseCase>();
  final GetJobUseCase getJobUseCase = sl<GetJobUseCase>();
  final CreateJobUseCase createJobUseCase = sl<CreateJobUseCase>();
  final UpdateJobUseCase updateJobUseCase = sl<UpdateJobUseCase>();
  final DeleteJobUseCase deleteJobUseCase = sl<DeleteJobUseCase>();
  final ApplyForJobUseCase applyForJobUseCase = sl<ApplyForJobUseCase>();
  final GetApplicationsUseCase getApplicationsUseCase =
      sl<GetApplicationsUseCase>();
  final GetApplicationUseCase getApplicationUseCase =
      sl<GetApplicationUseCase>();
  final UpdateApplicationStatusUseCase updateApplicationStatusUseCase =
      sl<UpdateApplicationStatusUseCase>();
  final CancelApplicationUseCase cancelApplicationUseCase =
      sl<CancelApplicationUseCase>();
  final GetDistinctLocationsUseCase getDistinctLocationsUseCase =
      sl<GetDistinctLocationsUseCase>();

  JobsCubit() : super(JobsInitial());

  Future<void> fetchAllJobs({
    String? query,
    String? location,
    String? dateFilter,
    String? sortBy,
    int page = 0,
    int size = 10,
  }) async {
    emit(JobsLoading());
    final result = await getAllJobsUseCase.call(
      param: GetAllJobsParams(
        query: query,
        location: location,
        dateFilter: dateFilter,
        sortBy: sortBy,
        page: page,
        size: size,
      ),
    );
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to fetch jobs';
        print('Fetch all jobs error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (jobs) {
        print('Fetch all jobs success: ${jobs.length} jobs');
        emit(JobsLoaded(jobs));
      },
    );
  }

  Future<void> fetchMyPublishedJobs() async {
    emit(JobsLoading());
    final result = await getMyPublishedJobsUseCase.call(param: null);
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to fetch published jobs';
        print('Fetch my published jobs error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (jobs) {
        print('Fetch my published jobs success: ${jobs.length} jobs');
        emit(JobsLoaded(jobs));
      },
    );
  }

  Future<void> fetchAvailableJobs({
    String? query,
    String? location,
    String? minSalary,
    String? maxSalary,
    String? dateFilter,
    int page = 0,
    int size = 10,
  }) async {
    emit(JobsLoading());
    try {
      print(
        'Appel de fetchAvailableJobs avec: query=$query, location=$location, '
        'minSalary=$minSalary, maxSalary=$maxSalary, dateFilter=$dateFilter, '
        'page=$page, size=$size',
      );
      final result = await getAvailableJobsUseCase.call(
        param: GetAvailableJobsParams(
          query: query,
          location: location,
          minSalary: minSalary,
          maxSalary: maxSalary,
          dateFilter: dateFilter,
          page: page,
          size: size,
        ),
      );
      result.fold(
        (error) {
          final errorMessage =
              error.response?.data['message']?.toString() ??
              error.message ??
              'Échec de la récupération des emplois disponibles';
          print(
            'Erreur fetchAvailableJobs: $errorMessage, réponse: ${error.response?.data}',
          );
          emit(JobsError(errorMessage));
        },
        (jobs) {
          print(
            'Succès fetchAvailableJobs: ${jobs.length} emplois: ${jobs.map((j) => j.title).toList()}',
          );
          emit(JobsLoaded(jobs));
        },
      );
    } catch (e) {
      print('Exception fetchAvailableJobs: $e');
      emit(JobsError('Erreur inattendue: $e'));
    }
  }

  Future<void> fetchJob(String jobId) async {
    emit(JobsLoading());
    final result = await getJobUseCase.call(param: jobId);
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to fetch job';
        print('Fetch job error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (job) {
        print('Fetch job success: ${job.title}');
        emit(JobLoaded(job));
      },
    );
  }

  Future<void> createJob(Map<String, dynamic> jobData) async {
    emit(JobsLoading());
    final result = await createJobUseCase.call(param: jobData);
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to create job';
        print('Create job error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (job) {
        print('Create job success: ${job.title}');
        emit(JobLoaded(job));
      },
    );
  }

  Future<void> updateJob(String jobId, Map<String, dynamic> jobData) async {
    emit(JobsLoading());
    final result = await updateJobUseCase.call(
      param: UpdateJobParams(jobId: jobId, jobData: jobData),
    );
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to update job';
        print('Update job error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (job) {
        print('Update job success: ${job.title}');
        emit(JobLoaded(job));
      },
    );
  }

  Future<void> deleteJob(String jobId) async {
    emit(JobsLoading());
    final result = await deleteJobUseCase.call(param: jobId);
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to delete job';
        print('Delete job error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (_) {
        print('Delete job success');
        emit(JobsInitial());
      },
    );
  }

  Future<void> applyForJob(
    String jobId,
    Map<String, dynamic>? applicationData,
  ) async {
    emit(JobsLoading());
    final result = await applyForJobUseCase.call(
      param: ApplyForJobParams(jobId: jobId, applicationData: applicationData),
    );
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to apply for job';
        print('Apply for job error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (_) {
        print('Apply for job success');
        emit(JobsInitial());
      },
    );
  }

  Future<void> fetchApplications({
    String? status,
    String? query,
    String? jobId,
    int page = 0,
    int size = 10,
  }) async {
    emit(JobsLoading());
    final result = await getApplicationsUseCase.call(
      param: GetApplicationsParams(
        status: status,
        query: query,
        jobId: jobId,
        page: page,
        size: size,
      ),
    );
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to fetch applications';
        print('Fetch applications error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (applications) {
        print(
          'Fetch applications success: ${applications.length} applications',
        );
        emit(ApplicationsLoaded(applications));
      },
    );
  }

  Future<void> fetchApplication(String applicationId) async {
    emit(JobsLoading());
    final result = await getApplicationUseCase.call(param: applicationId);
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to fetch application';
        print('Fetch application error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (application) {
        print('Fetch application success: ${application.id}');
        emit(ApplicationLoaded(application));
      },
    );
  }

  Future<void> updateApplicationStatus(
    String applicationId,
    int statusId,
  ) async {
    emit(JobsLoading());
    final result = await updateApplicationStatusUseCase.call(
      param: UpdateApplicationStatusParams(
        applicationId: applicationId,
        statusId: statusId,
      ),
    );
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to update application status';
        print('Update application status error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (application) {
        print('Update application status success: ${application.id}');
        emit(ApplicationLoaded(application));
      },
    );
  }

  Future<void> cancelApplication(String applicationId) async {
    emit(JobsLoading());
    final result = await cancelApplicationUseCase.call(param: applicationId);
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to cancel application';
        print('Cancel application error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (application) {
        print('Cancel application success: ${application.id}');
        emit(ApplicationLoaded(application));
      },
    );
  }

  Future<void> fetchDistinctLocations() async {
    emit(JobsLoading());
    final result = await getDistinctLocationsUseCase.call(param: null);
    result.fold(
      (error) {
        final errorMessage =
            error.response?.data['message']?.toString() ??
            error.message ??
            'Failed to fetch locations';
        print('Fetch locations error: $errorMessage');
        emit(JobsError(errorMessage));
      },
      (locations) {
        print('Fetch locations success: ${locations.length} locations');
        emit(LocationsLoaded(locations));
      },
    );
  }
}
