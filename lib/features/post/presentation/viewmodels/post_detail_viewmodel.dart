import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/post_display.dart';
import '../providers/post_dependency_providers.dart';
import '../providers/post_event_provider.dart';
import '../state_models/post_detail_state_model.dart';

part 'post_detail_viewmodel.g.dart';

@riverpod
class PostDetailViewModel extends _$PostDetailViewModel {
  Object? _key;

  @override
  FutureOr<PostDetailStateModel> build(String postId) async {
    _key = Object();
    ref.onDispose(() => _key = null);

    // ✨ --- 자기인식 로직: 수정 이벤트를 스스로 구독합니다. --- ✨
    ref.listen<PostDisplay?>(postUpdatedEventProvider, (previous, updatedPost) {
      // 수정 이벤트가 발생했고, 그 ID가 나의 postId와 같다면,
      if (updatedPost != null && updatedPost.postId == postId) {
        // 나의 상태를 수동으로 새로운 데이터로 업데이트합니다.
        final currentModel = state.valueOrNull;
        if (currentModel != null) {
          state = AsyncData(currentModel.copyWith(post: updatedPost));
        }
      }
    });

    final getPostDetailUseCase = ref.watch(getPostDetailUseCaseProvider);
    final result = await getPostDetailUseCase(postId);

    return result.fold(
      (failure) => throw failure,
      (post) => PostDetailStateModel(post: post),
    );
  }

  Future<void> toggleLike() async {
    final initialModel = state.valueOrNull;
    if (initialModel == null) return;

    final originalPost = initialModel.post;

    // 1. 낙관적 업데이트: UI 즉시 반영
    final optimisticPost = originalPost.copyWith(
      currentUserLiked: !originalPost.currentUserLiked,
      likesCount: originalPost.currentUserLiked
          ? originalPost.likesCount - 1
          : originalPost.likesCount + 1,
    );
    state = AsyncData(
      initialModel.copyWith(post: optimisticPost, transientFailure: () => null),
    );

    // 2. 서버에 실제 요청
    final toggleLikeUseCase = ref.read(toggleLikeUseCaseProvider);
    final result = await toggleLikeUseCase(originalPost.postId);

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    result.fold(
      (failure) {
        // 3-A. 실패 시: UI를 원래 상태로 롤백하고 transientFailure update
        state = AsyncData(
          latestModel.copyWith(
            post: originalPost,
            transientFailure: () => failure,
          ),
        );
      },
      (likeResult) {
        // 3-B. 성공 시: 서버가 보내준 데이터로 UI 보정
        final authoritativePost = originalPost.copyWith(
          currentUserLiked: likeResult.liked,
          likesCount: likeResult.likesCount,
        );
        state = AsyncData(latestModel.copyWith(post: authoritativePost));

        // 앱 전역에 이벤트 전파
        ref.read(postUpdatedEventProvider.notifier).update(authoritativePost);
      },
    );
  }

  Future<void> deletePost() async {
    final initialModel = state.valueOrNull;
    if (initialModel == null) return;

    state = AsyncData(initialModel.copyWith(isSubmitting: true));

    final capturedKey = _key;

    await Future.delayed(const Duration(seconds: 1));

    final deletePostUseCase = ref.read(deletePostUseCaseProvider);
    final result = await deletePostUseCase(initialModel.post.postId);

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    result.fold(
      (failure) {
        // 실패 시: transientFailure 업데이트
        if (capturedKey == _key) {
          state = AsyncData(
            latestModel.copyWith(
              isSubmitting: false,
              transientFailure: () => failure,
            ),
          );
        }
      },
      (_) {
        if (initialModel.post.imageUrl != null) {
          ref.read(deletePostFolderUseCaseProvider)(initialModel.post.postId);
        }
        ref
            .read(postDeletedEventProvider.notifier)
            .notify(initialModel.post.postId);

        if (capturedKey == _key) {
          state = AsyncData(
            latestModel.copyWith(isSubmitting: false, deletionSuccess: true),
          );
        }
      },
    );
  }

  void clearTransientFailure() {
    final currentModel = state.valueOrNull;
    if (currentModel != null && currentModel.transientFailure != null) {
      state = AsyncData(currentModel.copyWith(transientFailure: () => null));
    }
  }
}
