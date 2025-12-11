class ApiUrls {
  static const String address = '192.168.68.191:8080';
  static const String baseUrl = 'http://$address/api';
  static const String accountsBaseUrl = '$baseUrl/accounts';

  // Authentification
  static const String loginUrl = '$accountsBaseUrl/login';
  static const String signupUrl = '$accountsBaseUrl/signup';
  static const String refreshUrl = '$accountsBaseUrl/refresh';

  // Profil
  static const String getUserProfileUrl = '$accountsBaseUrl/me';
  static const String updateProfileUrl = '$accountsBaseUrl/update';
  static const String listUsersUrl = '$accountsBaseUrl/users';
  static const String toggleBanUrl = '$accountsBaseUrl/toggle-ban';
  static const String deleteAccountUrl = '$accountsBaseUrl/delete';
  static const String changePasswordUrl = '$accountsBaseUrl/password/change';

  // Offres d'emploi
  static const String createJobUrl = '$baseUrl/jobs';
  static const String getJobUrl = '$baseUrl/jobs';
  static const String updateJobUrl = '$baseUrl/jobs';
  static const String getAllJobsUrl = '$baseUrl/jobs';
  static const String getMyPublishedJobsUrl = '$baseUrl/jobs/my-published-jobs';
  static const String getAvailableJobsUrl = '$baseUrl/jobs/available-jobs';
  static const String applyForJobUrl = '$baseUrl/jobs';
  static const String getApplicationsUrl = '$baseUrl/jobs/applications';
  static const String getApplicationUrl = '$baseUrl/jobs/applications';
  static const String updateApplicationStatusUrl = '$baseUrl/jobs/applications';
  static const String cancelApplicationUrl = '$baseUrl/jobs/applications';
  static const String getDistinctLocationsUrl = '$baseUrl/jobs/locations';
}
