import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/my_post_list_viewmodel.dart';
import 'post_card.dart';

class MyPostList extends ConsumerWidget {
  const MyPostList({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myPostsAsyncValue = ref.watch(myPostListViewModelProvider(userId));

    return myPostsAsyncValue.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Failed to load posts: $error',
            textAlign: TextAlign.center,
          ),
        ),
      ),
      data: (state) {
        if (state.posts.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Text('No posts yet!'),
            ),
          );
        }

        // PostCard는 이미 만들어져 있으므로 재사용합니다.
        // 스크롤이 중첩되지 않도록 physics를 설정합니다.
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.hasReachedMax
              ? state.posts.length
              : state.posts.length + 1,
          itemBuilder: (context, index) {
            if (index >= state.posts.length) {
              return state.isFetchingNextPage
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : const SizedBox.shrink();
            }

            return PostCard(post: state.posts[index]);
          },
        );
      },
    );
  }
}
