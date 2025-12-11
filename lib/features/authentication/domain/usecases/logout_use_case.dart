import 'package:job_portal_mobile/core/usecases/future_usecase.dart';
import 'package:job_portal_mobile/features/authentication/domain/repository/auth_repository.dart';
import 'package:job_portal_mobile/service_locator.dart';

class LogoutUseCase implements Usecase<void, NoParams> {
  @override
  Future<void> call({NoParams? param}) async {
    return sl<AuthRepository>().logout();
  }
}

class NoParams {}
