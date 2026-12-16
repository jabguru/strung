/// Centralized API endpoint paths. `baseUrl` is set once at app startup —
/// from `FlavorManager.apiBaseUrl` if multi-flavor is enabled, otherwise a
/// fixed constant.
class Endpoints {
  Endpoints._();

  static late String baseUrl;

  // ! HEALTH_CHECK
  static const String getHealthStatus = '/health';

  // ! AUTHENTICATION
  static const String login = '/auth/customer/login';
  static const String getUser = '/auth/me';

  // ! DASHBOARD
  static const String users = '/users/customers';
  static const String transfer = '/transactions/transfer';

  // Add new feature endpoints below, grouped with a `// ! FEATURE_NAME` banner,
  // matching the convention new-flutter-feature looks for when adding to this file.
}
