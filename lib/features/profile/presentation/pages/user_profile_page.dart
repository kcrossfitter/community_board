import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../post/presentation/state_models/post_list_state_model.dart';
import '../../../post/presentation/viewmodels/my_post_list_viewmodel.dart';
import '../../../post/presentation/widgets/my_post_list.dart';
import '../viewmodels/user_profile_viewmodel.dart';

class UserProfilePage extends ConsumerWidget {
  const UserProfilePage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // [추가 제안] MyPostListViewModel의 일시적 오류를 처리하기 위한 리스너
    // userProfileAsyncValue.whenOrNull을 사용하여 profile 데이터가 있을 때만 listen
    final profile = ref.watch(userProfileViewModelProvider(userId)).valueOrNull;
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

    final userProfileAsyncValue = ref.watch(
      userProfileViewModelProvider(userId),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          userProfileAsyncValue.valueOrNull?.username ?? 'User Profile',
        ),
      ),
      body: userProfileAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
        data: (profile) {
          return RefreshIndicator(
            onRefresh: () async {
              if (profile.role == Roles.admin) {
                ref.invalidate(myPostListViewModelProvider(profile.id));
              }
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
                                    const CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error_outline, size: 18),
                                fit: BoxFit.cover,
                                width: 120, // radius * 2
                                height: 120, // radius * 2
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

                    if (profile.role == Roles.admin) ...[
                      const SizedBox(height: 32),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          "${profile.username}'s Posts",
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      MyPostList(userId: profile.id),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
