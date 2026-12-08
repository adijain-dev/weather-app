class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const results = '/results';
  static const history = '/history';

  /// `/results?city=New%20York` (query parameters are encoded for us).
  static String resultsFor(String city) =>
      Uri(path: results, queryParameters: {'city': city}).toString();
}
