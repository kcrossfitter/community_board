import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/constants/app_constants.dart';
// import '../../../../core/usecase/usecase.dart';
// import '../../../../core/utils/ui_utils.dart';
// import '../../../auth/presentation/providers/auth_dependency_providers.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../post/presentation/state_models/post_list_state_model.dart';
import '../../../post/presentation/viewmodels/my_post_list_viewmodel.dart';
import '../../../post/presentation/widgets/my_post_list.dart';
import '../viewmodels/profile_viewmodel.dart';

class MyProfilePage extends ConsumerWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // [추가 제안] MyPostListViewModel의 일시적 오류를 처리하기 위한 리스너
    // profileState.whenOrNull을 사용하여 profile 데이터가 있을 때만 listen
    final profile = ref.watch(profileViewModelProvider).valueOrNull;
    if (profile != null && profile.role == Roles.admin) {
      ref.listen<AsyncValue<PostListStateModel>>(
        myPostListViewModelProvider(profile.id),
        (previous, next) {
          final prevFailure = previous?.valueOrNull?.transientFailure;
          final nextFailure = next.valueOrNull?.transientFailure;

          if (prevFailure == null && nextFailure != null) {
            showErrorSnackbar(context, message: nextFailure.message);
            ref
                .read(myPostListViewModelProvider(profile.id).notifier)
                .clearTransientFailure();
          }
        },
      );
    }

    final profileState = ref.watch(profileViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: () {
              context.pushNamed(RouteNames.profileEdit);
            },
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () async {
              await ref.read(profileViewModelProvider.notifier).logout();
            },
            // onPressed: () async {
            //   final result = await ref
            //       .read(logoutUseCaseProvider)
            //       .call(const NoParams());
            //   if (result.isLeft() && context.mounted) {
            //     final failure = result.fold((l) => l, (_) => null);
            //     showErrorSnackbar(
            //       context,
            //       message: 'Logout Failure: ${failure?.message}',
            //     );
            //   }
            // },
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: profileState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
        data: (profile) {
          // if (profile == null) {
          //   return const Center(child: Text('Profile Not Found.'));
          // }

          return RefreshIndicator(
            onRefresh: () async {
              if (profile.role == Roles.admin) {
                ref.invalidate(myPostListViewModelProvider(profile.id));
              }
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 200) {
                  if (profile.role == Roles.admin) {
                    ref
                        .read(myPostListViewModelProvider(profile.id).notifier)
                        .fetchNextPage();
                  }
                }
                return false;
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      CircleAvatar(
                        radius: 60,
                        child: profile.avatarUrl == null
                            ? const Icon(Icons.person, size: 60)
                            : ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: profile.avatarUrl!,
                                  placeholder: (context, url) =>
                                      const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error_outline),
                                  fit: BoxFit.cover,
                                  width: 120,
                                  height: 120,
                                ),
                              ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        profile.username,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Role: ${profile.role}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),

                      // The admin's post list
                      if (profile.role == Roles.admin) ...[
                        const SizedBox(height: 32),
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'My Posts',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        MyPostList(userId: profile.id),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: profileState.whenOrNull(
        data: (profile) {
          if (profile.role == Roles.admin) {
            // if (profile?.role == Roles.admin) {
            return FloatingActionButton(
              heroTag: null,
              onPressed: () {
                print('postCreate pushed');
                context.push(RoutePaths.postCreate);
              },
              tooltip: 'Create Post',
              child: const Icon(Icons.add),
            );
          }
          return null;
        },
      ),
    );
  }
}
