import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/auth/presentation/pages/signup_page.dart';
// import '../../../features/post/presentation/pages/create_post_page.dart';
import '../../../features/post/presentation/pages/post_detail_page.dart';
import '../../../features/post/presentation/pages/post_form_page.dart';
import '../../../features/post/presentation/pages/post_page.dart';
import '../../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../../features/profile/presentation/pages/my_profile_page.dart';
import '../../../features/profile/presentation/pages/user_profile_page.dart';
import '../../../features/search/presentation/pages/search_page.dart';
import '../../../features/splash/presentation/pages/splash_page.dart';
import '../../providers/auth_providers.dart';
import '../../widgets/error_page.dart';
import '../../widgets/scaffold_with_nav_bar.dart';
import 'route_constants.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    redirect: (BuildContext context, GoRouterState state) {
      final wasRefreshed = ref.read(authEventFlagProvider);
      if (wasRefreshed) {
        ref.read(authEventFlagProvider.notifier).clear();
        return null; // ✅ redirect 하지 않음
      }

      final authState = ref.read(authStateStreamProvider);

      final String location = state.matchedLocation;

      final isSplash = location == RoutePaths.splash;
      final isAuthRoute =
          location == RoutePaths.login || location == RoutePaths.signup;

      // 1. 인증 상태 로딩 중일 때 처리
      if (authState is AsyncLoading) {
        // 아직 초기값이 없거나 로딩 중
        // Splash 화면이 아니면 Splash 화면으로, Splash 화면이면 그대로 둠
        return isSplash ? null : RoutePaths.splash;
      }

      // 2. 인증 stream에서 에러가 발생했을 때 처리
      if (authState is AsyncError) {
        // 인증 페이지가 아니면 로그인 페이지로 이동
        return isAuthRoute ? null : RoutePaths.login;
      }

      // 3. 인증 상태 check (User object 가져오기)
      final user = authState.valueOrNull;
      final bool loggedIn = user != null;

      // 4. redirection logic
      if (loggedIn) {
        // 로그인 상태
        // 스플래시나 로그인/회원가입 페이지에 있다면 메인 페이지로
        if (isSplash || isAuthRoute) return RoutePaths.post;
      } else {
        // 로그이웃 상태
        // 스플래시, 로그인/회원가입 페이지가 아니라면 로그인 페이지로
        if (!isAuthRoute) return RoutePaths.login;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash, // /splash
        name: RouteNames.splash,
        builder: (BuildContext context, GoRouterState state) {
          return const SplashPage();
        },
      ),
      GoRoute(
        path: RoutePaths.login, // /login
        name: RouteNames.login,
        builder: (BuildContext context, GoRouterState state) {
          return const LoginPage();
        },
      ),
      GoRoute(
        path: RoutePaths.signup, // /signup
        name: RouteNames.signup,
        builder: (BuildContext context, GoRouterState state) {
          return const SignupPage();
        },
      ),
      GoRoute(
        path: RoutePaths.postCreate, // /create
        name: RouteNames.postCreate,
        // fullscreenDialog: true, // Modal 처럼 보이게 할 수 있음
        builder: (context, state) {
          print('Go to PostFormPage');
          return const PostFormPage();
        },
        // builder: (context, state) => const CreatePostPage(),
      ),
      GoRoute(
        path: RoutePaths.userDetail, // /user/:userId
        name: RouteNames.userDetail,
        builder: (context, state) {
          final userId = state.pathParameters['userId']!;
          return UserProfilePage(userId: userId);
        },
      ),
      GoRoute(
        path: RoutePaths.postDetail, // /post-detail/:postId
        name: RouteNames.postDetail,
        builder: (context, state) {
          final postId = state.pathParameters['postId']!;
          return PostDetailPage(postId: postId);
        },
        routes: [
          // ✨ PostEditPage를 PostDetailPage의 하위 경로로 설정
          GoRoute(
            path: RoutePaths.postEdit, // edit
            name: RouteNames.postEdit,
            builder: (context, state) {
              final postId = state.pathParameters['postId'];
              return PostFormPage(postId: postId);
              // return CreatePostPage(postId: postId);
            },
          ),
        ],
      ),

      // Bottom Navigation Bar를 포함하는 ShellRoute
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // Post tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.post,
                name: RouteNames.post,
                builder: (context, state) {
                  return const PostPage();
                },
              ),
            ],
          ),

          // Search tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.search,
                name: RouteNames.search,
                builder: (context, state) {
                  return const SearchPage();
                },
              ),
            ],
          ),

          // Profile tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile, // /profile
                name: RouteNames.profile,
                builder: (context, state) {
                  return const MyProfilePage();
                },
                routes: [
                  GoRoute(
                    path: RoutePaths.profileEdit, // /profile/edit
                    name: RouteNames.profileEdit,
                    builder: (context, state) {
                      return const EditProfilePage();
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => ErrorPage(error: state.error),
  );
}
