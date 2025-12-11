import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/jobs/data/models/application.dart';
import 'package:job_portal_mobile/features/jobs/domain/repository/jobs_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class UpdateApplicationStatusUseCase
    implements
        Usecase<
          Either<DioException, JobApplication>,
          UpdateApplicationStatusParams
        > {
  @override
  Future<Either<DioException, JobApplication>> call({
    UpdateApplicationStatusParams? param,
  }) async {
    if (param == null) {
      throw ArgumentError('UpdateApplicationStatusParams must not be null');
    }
    return sl<JobsRepository>().updateApplicationStatus(
      param.applicationId,
      param.statusId,
    );
  }
}

class UpdateApplicationStatusParams {
  final String applicationId;
  final int statusId;

  UpdateApplicationStatusParams({
    required this.applicationId,
    required this.statusId,
  });
}
