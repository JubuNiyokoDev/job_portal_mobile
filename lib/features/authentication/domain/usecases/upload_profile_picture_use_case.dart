import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class UploadProfilePictureUseCase
    implements
        Usecase<Either<DioException, String>, UploadProfilePictureParams> {
  @override
  Future<Either<DioException, String>> call({
    UploadProfilePictureParams? param,
  }) async {
    if (param == null) {
      throw ArgumentError('UploadProfilePictureParams must not be null');
    }
    return sl<AuthRepository>().uploadProfilePicture(
      param.username,
      param.imageFile,
    );
  }
}

class UploadProfilePictureParams {
  final String username;
  final File imageFile;

  UploadProfilePictureParams({required this.username, required this.imageFile});
}
