import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/profile_event_provider.dart';
import '../../domain/entities/post_display.dart';
import '../../domain/usecases/get_my_posts_usecase.dart';
import '../providers/post_dependency_providers.dart';
import '../providers/post_event_provider.dart';
import '../state_models/post_list_state_model.dart';

part 'my_post_list_viewmodel.g.dart';

int _pageSize = 3;

@riverpod
class MyPostListViewModel extends _$MyPostListViewModel {
  @override
  FutureOr<PostListStateModel> build(String userId) async {
    _subscribeToEvents();

    final getMyPostsUseCase = ref.watch(getMyPostsUseCaseProvider);
    final result = await getMyPostsUseCase(
      GetMyPostsParams(userId: userId, offset: 0, limit: _pageSize),
    );

    return result.fold(
      (failure) => throw failure,
      (posts) => PostListStateModel(
        posts: posts,
        hasReachedMax: posts.length < _pageSize,
      ),
    );
  }

  Future<void> fetchNextPage() async {
    final initialModel = state.valueOrNull;

    if (initialModel == null ||
        initialModel.isFetchingNextPage ||
        initialModel.hasReachedMax) {
      return;
    }

    state = AsyncData(initialModel.copyWith(isFetchingNextPage: true));

    await Future.delayed(const Duration(seconds: 1));

    final getMyPostsUseCase = ref.read(getMyPostsUseCaseProvider);
    final result = await getMyPostsUseCase(
      GetMyPostsParams(
        userId: userId,
        offset: initialModel.posts.length,
        limit: _pageSize,
      ),
    );

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    result.fold(
      (failure) {
        state = AsyncData(
          latestModel.copyWith(
            isFetchingNextPage: false,
            transientFailure: () => failure,
          ),
        );
      },
      (newPosts) {
        state = AsyncData(
          latestModel.copyWith(
            posts: [...latestModel.posts, ...newPosts],
            hasReachedMax: newPosts.length < _pageSize,
            isFetchingNextPage: false,
          ),
        );
      },
    );
  }

  Future<void> _fetchOnePostToRefill() async {
    final initialModel = state.valueOrNull;
    if (initialModel == null ||
        initialModel.hasReachedMax ||
        initialModel.isFetchingNextPage) {
      return;
    }

    final getMyPostsUseCase = ref.read(getMyPostsUseCaseProvider);
    final result = await getMyPostsUseCase(
      GetMyPostsParams(
        userId: userId,
        offset: initialModel.posts.length,
        limit: 1,
      ),
    );

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    result.fold(
      (failure) {
        state = AsyncData(
          latestModel.copyWith(transientFailure: () => failure),
        );
      },
      (newPosts) {
        if (newPosts.isNotEmpty) {
          state = AsyncData(
            latestModel.copyWith(posts: [...latestModel.posts, ...newPosts]),
          );
        } else {
          state = AsyncData(latestModel.copyWith(hasReachedMax: true));
        }
      },
    );
  }

  void _subscribeToEvents() {
    // '좋아요' 등 다른 곳에서 게시물이 업데이트되면, 이 리스트의 상태도 자동으로 업데이트합니다.
    ref.listen<PostDisplay?>(postUpdatedEventProvider, (previous, next) {
      if (next == null) return;

      final currentModel = state.valueOrNull;
      if (currentModel == null) return;

      final updatedList = currentModel.posts.map((post) {
        return post.postId == next.postId ? next : post;
      }).toList();

      state = AsyncData(currentModel.copyWith(posts: updatedList));
    });

    ref.listen<PostDisplay?>(postCreatedEventProvider, (previous, newPost) {
      if (newPost == null) return;

      final currentModel = state.valueOrNull;
      if (currentModel == null) return;

      // 새로 생성된 게시물이 현재 사용자의 것이라면 목록 맨 앞에 추가
      if (newPost.authorId == userId) {
        // 중복 추가 방지
        if (currentModel.posts.any((p) => p.postId == newPost.postId)) return;

        final updatedPosts = [newPost, ...currentModel.posts];
        state = AsyncData(currentModel.copyWith(posts: updatedPosts));
      }
    });

    // ✨ 새로운 PostDeletedEvent 리스너를 추가합니다.
    ref.listen<String?>(postDeletedEventProvider, (previous, deletedPostId) {
      // 이벤트가 발생하고(deletedPostId가 null이 아니고), 현재 상태가 정상 데이터일 때만 동작합니다.
      if (deletedPostId != null) {
        final currentModel = state.valueOrNull;
        if (currentModel == null) return;

        // 1. 로컬 목록에서 해당 게시물을 제거합니다.
        final updatedList = currentModel.posts
            .where((post) => post.postId != deletedPostId)
            .toList();

        // 목록에 변화가 있었는지 확인 (삭제된 post가 이 목록에 있었는지)
        if (updatedList.length < currentModel.posts.length) {
          // 2. 제거된 목록으로 상태를 즉시 업데이트합니다.
          state = AsyncData(currentModel.copyWith(posts: updatedList));

          // 3. 목록을 채우기 위한 새 게시물 가져오기를 트리거합니다.
          _fetchOnePostToRefill();
        }
      }
    });

    // Profile update event 구독
    ref.listen<Profile?>(profileUpdatedEventProvider, (
      previous,
      updatedProfile,
    ) {
      if (updatedProfile == null) return;
      final currentModel = state.valueOrNull;
      if (currentModel == null) return;

      // 현재 목록에 있는 게시물 중, authorId가 일치하는 게시물을 찾아
      final newPosts = currentModel.posts.map((post) {
        if (post.authorId == updatedProfile.id) {
          return post.copyWith(
            authorUsername: updatedProfile.username,
            authorAvatarUrl: () => updatedProfile.avatarUrl,
          );
        }
        return post;
      }).toList();

      // 갱신된 목록으로 상태 업데이트
      state = AsyncData(currentModel.copyWith(posts: newPosts));
    });
  }

  void clearTransientFailure() {
    final currentModel = state.valueOrNull;
    if (currentModel != null && currentModel.transientFailure != null) {
      state = AsyncData(currentModel.copyWith(transientFailure: () => null));
    }
  }
}
