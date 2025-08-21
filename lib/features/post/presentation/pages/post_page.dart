import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/ui_utils.dart';
import '../state_models/post_list_state_model.dart';
import '../viewmodels/post_list_viewmodel.dart';
import '../widgets/post_card.dart';

class PostPage extends ConsumerStatefulWidget {
  const PostPage({super.key});

  @override
  ConsumerState<PostPage> createState() => _PostPageState();
}

class _PostPageState extends ConsumerState<PostPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(postListViewModelProvider.notifier).fetchNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<PostListStateModel>>(postListViewModelProvider, (
      previous,
      next,
    ) {
      final model = next.valueOrNull;

      if (model != null && model.scrollToTop) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
        ref.read(postListViewModelProvider.notifier).consumeScrollEvent();
      }

      final prevFailure = previous?.valueOrNull?.transientFailure;
      final nextFailure = next.valueOrNull?.transientFailure;
      if (prevFailure == null && nextFailure != null) {
        showErrorSnackbar(context, message: nextFailure.message);
        // snackbar를 보여준 후 에러 상태를 다시 null로 만들어 중복 표시 방지
        ref.read(postListViewModelProvider.notifier).clearTransientFailure();
      }
    });

    final postListAsyncValue = ref.watch(postListViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Post')),
      body: postListAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          return Center(child: Text('Error: $error'));
        },
        data: (PostListStateModel model) {
          if (model.posts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  'There are no posts yet.\nLog in with an admin account to create your first post!',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(postListViewModelProvider);
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              controller: _scrollController,
              itemCount: model.hasReachedMax
                  ? model.posts.length
                  : model.posts.length + 1,
              itemBuilder: (context, index) {
                if (index >= model.posts.length) {
                  return model.isFetchingNextPage
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : const SizedBox.shrink();
                }
                final post = model.posts[index];
                return PostCard(post: post);
              },
            ),
          );
        },
      ),
    );
  }
}
