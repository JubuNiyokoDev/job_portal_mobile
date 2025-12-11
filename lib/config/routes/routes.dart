import 'package:flutter/material.dart';
import 'package:job_portal_mobile/core/widgets/background_widget.dart';
import 'package:job_portal_mobile/features/authentication/presentation/pages/change_password_page.dart';
import 'package:job_portal_mobile/features/authentication/presentation/pages/edit_profile_page.dart';
import 'package:job_portal_mobile/features/authentication/presentation/pages/list_users_page.dart';
import 'package:job_portal_mobile/features/authentication/presentation/pages/login_page.dart';
import 'package:job_portal_mobile/features/authentication/presentation/pages/signup_page.dart';
import 'package:job_portal_mobile/features/authentication/presentation/pages/profile_page.dart';
import 'package:job_portal_mobile/features/jobs/data/models/job.dart';
import 'package:job_portal_mobile/features/jobs/presentation/pages/create_job_page.dart';
import 'package:job_portal_mobile/features/jobs/presentation/pages/edit_job_page.dart';
import 'package:job_portal_mobile/features/jobs/presentation/pages/job_detail_page.dart';
import 'package:job_portal_mobile/features/jobs/presentation/pages/application_detail_page.dart'; // New import

class AppRoutes {
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String listUsers = '/list-users';
  static const String forgotPassword = '/forgot-password';
  static const String createJob = '/create-job';
  static const String editJob = '/edit-job';
  static const String jobDetails = '/job-details';
  static const String applicationDetail = '/application-detail'; // New route

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(
          builder:
              (_) =>
                  const BackgroundWidget(showNavBar: false, child: LoginPage()),
        );
      case signup:
        return MaterialPageRoute(
          builder:
              (_) => const BackgroundWidget(
                showNavBar: false,
                child: SignupPage(),
              ),
        );
      case home:
        final args = settings.arguments as int?;
        return MaterialPageRoute(
          builder: (_) => BackgroundWidget(initialIndex: args ?? 0),
        );
      case profile:
        return MaterialPageRoute(
          builder:
              (_) => const BackgroundWidget(
                showNavBar: false,
                child: ProfilePage(),
              ),
        );
      case editProfile:
        return MaterialPageRoute(
          builder:
              (_) => const BackgroundWidget(
                showNavBar: false,
                child: EditProfilePage(),
              ),
        );
      case changePassword:
        return MaterialPageRoute(
          builder:
              (_) => const BackgroundWidget(
                showNavBar: false,
                child: ChangePasswordPage(),
              ),
        );
      case listUsers:
        return MaterialPageRoute(
          builder:
              (_) => const BackgroundWidget(
                showNavBar: false,
                child: ListUsersPage(),
              ),
        );
      case forgotPassword:
        return MaterialPageRoute(
          builder:
              (_) => const BackgroundWidget(
                showNavBar: false,
                child: Scaffold(
                  body: Center(child: Text('Forgot Password (TODO)')),
                ),
              ),
        );
      case createJob:
        return MaterialPageRoute(
          builder:
              (_) => const BackgroundWidget(
                showNavBar: false,
                child: CreateJobPage(),
              ),
        );
      case editJob:
        final job = settings.arguments as Job;
        return MaterialPageRoute(
          builder:
              (_) => BackgroundWidget(
                showNavBar: false,
                child: EditJobPage(job: job),
              ),
        );
      case jobDetails:
        final job = settings.arguments as Job;
        return MaterialPageRoute(
          builder:
              (_) => BackgroundWidget(
                showNavBar: false,
                child: JobDetailPage(job: job),
              ),
        );
      case applicationDetail:
        final applicationId = settings.arguments as String;
        return MaterialPageRoute(
          builder:
              (_) => BackgroundWidget(
                showNavBar: false,
                child: ApplicationDetailPage(applicationId: applicationId),
              ),
        );
      default:
        return MaterialPageRoute(
          builder:
              (_) =>
                  const Scaffold(body: Center(child: Text('Page not found'))),
        );
    }
  }
}
