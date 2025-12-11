import 'package:get_it/get_it.dart';
import 'package:job_portal_mobile/core/network/dio_client.dart';
import 'package:job_portal_mobile/features/authentication/data/data_sources/auth_api_service.dart';
import 'package:job_portal_mobile/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/change_password_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/delete_account_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/get_user_profile_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/list_users_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/login_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/logout_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/refresh_token_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/signup_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/toggle_ban_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/update_profile_use_case.dart';
import 'package:job_portal_mobile/features/authentication/domain/usecases/upload_profile_picture_use_case.dart';
import 'package:job_portal_mobile/features/authentication/presentation/bloc/auth_cubit.dart';
import 'package:job_portal_mobile/features/jobs/data/data_sources/jobs_api_service.dart';
import 'package:job_portal_mobile/features/jobs/data/repositories/jobs_repository_impl.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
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
import 'package:job_portal_mobile/features/jobs/presentation/bloc/jobs_cubit.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Enregistrer les dépendances de bas niveau en premier
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());
  sl.registerLazySingleton<JobsRepository>(() => JobsRepositoryImpl());
  sl.registerLazySingleton<RefreshTokenUseCase>(() => RefreshTokenUseCase());
  sl.registerLazySingleton<AuthApiService>(() => AuthApiServiceImpl());
  sl.registerLazySingleton<JobsApiService>(() => JobsApiServiceImpl());
  sl.registerLazySingleton<DioClient>(() => DioClient());

  // Usecases Authentification
  sl.registerLazySingleton<LoginUseCase>(() => LoginUseCase());
  sl.registerLazySingleton<SignupUseCase>(() => SignupUseCase());
  sl.registerLazySingleton<LogoutUseCase>(() => LogoutUseCase());
  sl.registerLazySingleton<GetUserProfileUseCase>(
    () => GetUserProfileUseCase(),
  );
  sl.registerLazySingleton<UpdateProfileUseCase>(() => UpdateProfileUseCase());
  sl.registerLazySingleton<ListUsersUseCase>(() => ListUsersUseCase());
  sl.registerLazySingleton<ToggleBanUseCase>(() => ToggleBanUseCase());
  sl.registerLazySingleton<DeleteAccountUseCase>(() => DeleteAccountUseCase());
  sl.registerLazySingleton<ChangePasswordUseCase>(
    () => ChangePasswordUseCase(),
  );
  sl.registerLazySingleton<UploadProfilePictureUseCase>(
    () => UploadProfilePictureUseCase(),
  );

  // Usecases Jobs
  sl.registerLazySingleton<GetAllJobsUseCase>(() => GetAllJobsUseCase());
  sl.registerLazySingleton<GetMyPublishedJobsUseCase>(
    () => GetMyPublishedJobsUseCase(),
  );
  sl.registerLazySingleton<GetAvailableJobsUseCase>(
    () => GetAvailableJobsUseCase(),
  );
  sl.registerLazySingleton<GetJobUseCase>(() => GetJobUseCase());
  sl.registerLazySingleton<CreateJobUseCase>(() => CreateJobUseCase());
  sl.registerLazySingleton<UpdateJobUseCase>(() => UpdateJobUseCase());
  sl.registerLazySingleton<DeleteJobUseCase>(() => DeleteJobUseCase());
  sl.registerLazySingleton<ApplyForJobUseCase>(() => ApplyForJobUseCase());
  sl.registerLazySingleton<GetApplicationsUseCase>(
    () => GetApplicationsUseCase(),
  );
  sl.registerLazySingleton<GetApplicationUseCase>(
    () => GetApplicationUseCase(),
  );
  sl.registerLazySingleton<UpdateApplicationStatusUseCase>(
    () => UpdateApplicationStatusUseCase(),
  );
  sl.registerLazySingleton<CancelApplicationUseCase>(
    () => CancelApplicationUseCase(),
  );
  sl.registerLazySingleton<GetDistinctLocationsUseCase>(
    () => GetDistinctLocationsUseCase(),
  );

  // Cubits
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit());
  sl.registerLazySingleton<JobsCubit>(() => JobsCubit());
}
