import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/weather/presentation/bloc/history_bloc.dart';
import '../../features/weather/presentation/bloc/weather_bloc.dart';
import '../../features/weather/presentation/pages/history_page.dart';
import '../../features/weather/presentation/pages/home_page.dart';
import '../../features/weather/presentation/pages/search_results_page.dart';
import '../di/injection_container.dart';
import 'app_routes.dart';

class AppRouter {
  final AuthBloc _authBloc;

  AppRouter(this._authBloc);

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _StreamRefreshNotifier(_authBloc.stream),
    redirect: _redirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      // Everything behind the login lives in this shell. The HistoryBloc is
      // created per signed-in user and disposed on logout, so one user's
      // data can never show up for the next one.
      ShellRoute(
        builder: (context, state, child) {
          final userId = _authBloc.state.user?.id ?? 0;
          return BlocProvider<HistoryBloc>(
            create: (_) =>
                sl<HistoryBloc>(param1: userId)..add(const HistoryLoaded()),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => BlocProvider<WeatherBloc>(
              create: (_) => sl<WeatherBloc>(),
              child: const HomePage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.results,
            builder: (context, state) {
              final city = state.uri.queryParameters['city']?.trim() ?? '';
              return BlocProvider<WeatherBloc>(
                create: (_) => sl<WeatherBloc>()..add(WeatherRequested(city)),
                child: SearchResultsPage(city: city),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.history,
            builder: (context, state) => const HistoryPage(),
          ),
        ],
      ),
    ],
  );

  /// Session protection: protected routes need an authenticated session.
  String? _redirect(BuildContext context, GoRouterState state) {
    final status = _authBloc.state.status;
    final location = state.matchedLocation;
    final isAuthPage =
        location == AppRoutes.login || location == AppRoutes.register;

    switch (status) {
      case AuthStatus.initial:
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      case AuthStatus.loading:
        return null;
      case AuthStatus.authenticated:
        if (location == AppRoutes.splash || isAuthPage) return AppRoutes.home;
        return null;
      case AuthStatus.unauthenticated:
      case AuthStatus.registered:
      case AuthStatus.failure:
        return isAuthPage ? null : AppRoutes.login;
    }
  }
}

class _StreamRefreshNotifier extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  _StreamRefreshNotifier(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
