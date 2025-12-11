import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class GetDistinctLocationsUseCase
    implements Usecase<Either<DioException, List<String>>, void> {
  @override
  Future<Either<DioException, List<String>>> call({void param}) async {
    return sl<JobsRepository>().getDistinctLocations();
  }
}
