import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/splash/splash_page.dart';
import '../../features/user_list/presentation/bloc/user_list_bloc.dart';
import '../../features/user_list/presentation/pages/user_list_page.dart';
import '../../features/video_call/presentation/bloc/video_call_bloc.dart';
import '../../features/video_call/presentation/pages/video_call_page.dart';
import '../di/service_locator.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      // Splash Route
      GoRoute(
        path: '/',
        builder:
            (context, state) =>
                BlocProvider(create: (context) => sl<AuthBloc>(), child: const SplashPage()),
      ),

      // Login Route
      GoRoute(
        path: '/login',
        builder:
            (context, state) =>
                BlocProvider(create: (context) => sl<AuthBloc>(), child: const LoginPage()),
      ),

      // User List Route
      GoRoute(
        path: '/users',
        builder:
            (context, state) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context) => sl<AuthBloc>()),
                BlocProvider(create: (context) => sl<UserListBloc>()),
              ],
              child: const UserListPage(),
            ),
      ),

      // Video Call Route
      GoRoute(
        path: '/video-call',
        builder:
            (context, state) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (context) => sl<AuthBloc>()),
                BlocProvider(create: (context) => sl<VideoCallBloc>()),
              ],
              child: const VideoCallPage(),
            ),
      ),
    ],
    errorBuilder:
        (context, state) => Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Page not found: ${state.uri}', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: () => context.go('/'), child: const Text('Go Home')),
              ],
            ),
          ),
        ),
  );
}
