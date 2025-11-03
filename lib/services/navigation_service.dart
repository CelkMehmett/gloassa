import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/blocs/analysis/analysis_bloc.dart';

// Pages
import '../presentation/pages/auth/login_view.dart';
import '../presentation/pages/auth/register_view.dart';
import '../presentation/pages/home/home_view.dart';
import '../presentation/pages/analysis/analysis_view.dart';
import '../presentation/pages/result/result_view.dart';

// Blocs
import '../presentation/blocs/auth/auth_bloc.dart';
import '../presentation/blocs/auth/auth_state.dart';

// Services
import '../services/injection_container.dart' as di;

class NavigationService {
  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    initialLocation: '/login',
    redirect: (BuildContext context, GoRouterState state) {
      final authBloc = context.read<AuthBloc>();
      final authState = authBloc.state;

  final currentLocation = state.toString();
  final isLoginLocation = currentLocation.contains('/login');
  final isRegisterLocation = currentLocation.contains('/register');
      final isAuthLocation = isLoginLocation || isRegisterLocation;

      // Eğer kullanıcı giriş yapmışsa ve auth sayfalarında ise home'a yönlendir
      if (authState is Authenticated && isAuthLocation) {
        return '/home';
      }

      // Eğer kullanıcı giriş yapmamışsa ve auth sayfalarında değilse login'e yönlendir
      if (authState is UnAuthenticated && !isAuthLocation) {
        return '/login';
      }

      // Diğer durumlarda yönlendirme yapma
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => BlocProvider(
          create: (context) => di.sl<AuthBloc>(),
          child: const LoginView(),
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => BlocProvider(
          create: (context) => di.sl<AuthBloc>(),
          child: const RegisterView(),
        ),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => BlocProvider(
          create: (context) => di.sl<AuthBloc>(),
          child: const HomeView(),
        ),
      ),
      GoRoute(
        path: '/analysis',
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => di.sl<AuthBloc>()),
            BlocProvider(create: (context) => di.sl<AnalysisBloc>()),
          ],
          child: const AnalysisView(),
        ),
      ),
      GoRoute(
        path: '/result',
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => di.sl<AuthBloc>()),
            BlocProvider(create: (context) => di.sl<AnalysisBloc>()),
          ],
          child: const ResultView(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Sayfa Bulunamadı',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Aradığınız sayfa: ${state.toString()}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Ana Sayfaya Dön'),
            ),
          ],
        ),
      ),
    ),
  );
}