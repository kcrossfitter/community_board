import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/profile_event_provider.dart';
import '../../domain/entities/post_display.dart';
import '../../domain/usecases/get_posts_usecase.dart';
import '../providers/post_dependency_providers.dart';
import '../providers/post_event_provider.dart';
import '../state_models/post_list_state_model.dart';
// import 'post_detail_viewmodel.dart';

part 'post_list_viewmodel.g.dart';

const _pageSize = 3;

@Riverpod(keepAlive: true)
class PostListViewModel extends _$PostListViewModel {
  @override
  FutureOr<PostListStateModel> build() async {
    _subscribeToEvents();

    final getPostsUseCase = ref.read(getPostsUseCaseProvider);
    final result = await getPostsUseCase(
      const GetPostsParams(offset: 0, limit: _pageSize),
    );

    return result.fold(
      (failure) {
        throw failure;
      },
      (posts) {
        return PostListStateModel(
          posts: posts,
          hasReachedMax: posts.length < _pageSize,
        );
      },
    );
  }

  Future<void> fetchNextPage() async {
    final initialModel = state.valueOrNull;

    // 이미 로딩 중이거나, 마지막 페이지에 도달했다면 실행하지 않음
    if (initialModel == null ||
        initialModel.isFetchingNextPage ||
        initialModel.hasReachedMax) {
      return;
    }

    state = AsyncData(initialModel.copyWith(isFetchingNextPage: true));

    await Future.delayed(const Duration(seconds: 1));

    final getPostsUseCase = ref.read(getPostsUseCaseProvider);
    final result = await getPostsUseCase(
      GetPostsParams(offset: initialModel.posts.length, limit: _pageSize),
    );

    // ✨ 새로운 상태를 업데이트할 때도 현재의 state.value를 기반으로 해야 함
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
        // 성공 시: 새로운 데이터를 기존 목록에 추가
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

    final getPostsUseCase = ref.read(getPostsUseCaseProvider);
    final result = await getPostsUseCase(
      GetPostsParams(offset: initialModel.posts.length, limit: 1),
    );

    // await 이후, 어떤 분기로 가든 가장 최신의 state를 먼저 확보합니다.
    final latestModel = state.valueOrNull;
    // 만약 그 사이에 provider가 dispose되는 등 state가 null이 되면, 아무것도 하지 않고 종료합니다.
    if (latestModel == null) return;

    result.fold(
      (failure) {
        // 실패하더라도 치명적인 에러는 아니므로, transientFailure로만 알립니다.
        state = AsyncData(
          latestModel.copyWith(transientFailure: () => failure),
        );
      },
      (newPosts) {
        // 서버에서 가져온 게시물이 없을 수도 있습니다 (마지막 페이지 직전).
        if (newPosts.isNotEmpty) {
          state = AsyncData(
            latestModel.copyWith(posts: [...latestModel.posts, ...newPosts]),
          );
        } else {
          // 새로 가져온 게시물이 없다면, 이제 마지막 페이지에 도달한 것입니다.
          state = AsyncData(latestModel.copyWith(hasReachedMax: true));
        }
      },
    );
  }

  Future<void> toggleLike(PostDisplay originalPost) async {
    final initialModel = state.valueOrNull;
    if (initialModel == null) return;

    final originalList = initialModel.posts;
    // 1. rollback을 위해 원본 게시물과 인덱스를 찾음
    final originalIndex = initialModel.posts.indexWhere(
      (n) => n.postId == originalPost.postId,
    );
    if (originalIndex == -1) return;

    // 2. UI에 즉시 반영할 '낙관적' 버전의 게시물 생성
    final optimisticPost = originalPost.copyWith(
      currentUserLiked: !originalPost.currentUserLiked,
      likesCount: originalPost.currentUserLiked
          ? originalPost.likesCount - 1
          : originalPost.likesCount + 1,
    );

    // 3. 리스트를 복사하여 '낙관적' 게시물로 교체하고 UI를 즉시 업데이트
    final optimisticList = List<PostDisplay>.from(originalList);
    optimisticList[originalIndex] = optimisticPost;

    state = AsyncData(initialModel.copyWith(posts: optimisticList));

    // 5. 백그라운드에서 실제 서버에 요청
    final toggleLikeUseCase = ref.read(toggleLikeUseCaseProvider);
    final result = await toggleLikeUseCase(originalPost.postId);

    final latestModel = state.valueOrNull;
    if (latestModel == null) return; // 중간에 상태가 바뀌었을 때를 대비

    // 6. 서버 요청 결과 처리
    result.fold(
      (failure) {
        // 6-A. 실패 시: UI를 원래 상태로 롤백
        state = AsyncData(
          latestModel.copyWith(
            posts: originalList,
            transientFailure: () => failure,
          ),
        );
      },
      (likeResult) {
        // 6-B. 성공 시: 서버가 보내준 최종 데이터로 UI를 다시 보정
        final authoritativePost = originalPost.copyWith(
          currentUserLiked: likeResult.liked,
          likesCount: likeResult.likesCount,
        );

        final finalList = List<PostDisplay>.from(latestModel.posts);
        finalList[originalIndex] = authoritativePost;
        state = AsyncData(latestModel.copyWith(posts: finalList));

        // 자신의 상태를 직접 업데이트

        // 업데이트 된 최종 아이템을 이벤트 프로바이더를 통해 앱 전체에 알림
        ref.read(postUpdatedEventProvider.notifier).update(authoritativePost);
      },
    );
  }

  void prependPost(PostDisplay newPost) {
    final currentModel = state.valueOrNull;
    if (currentModel == null) return;

    // 이미 목록에 있는 게시물인지 확인 (중복 추가 방지)
    if (currentModel.posts.any((p) => p.postId == newPost.postId)) return;

    state = AsyncData(
      currentModel.copyWith(
        posts: [newPost, ...currentModel.posts],
        scrollToTop: true,
      ),
    );
  }

  void consumeScrollEvent() {
    final currentModel = state.valueOrNull;
    if (currentModel != null && currentModel.scrollToTop) {
      state = AsyncData(currentModel.copyWith(scrollToTop: false));
    }
  }

  void clearTransientFailure() {
    final currentModel = state.valueOrNull;
    if (currentModel != null && currentModel.transientFailure != null) {
      state = AsyncData(currentModel.copyWith(transientFailure: () => null));
    }
  }

  void _subscribeToEvents() {
    ref.listen<PostDisplay?>(postCreatedEventProvider, (previous, next) {
      if (next != null) {
        final currentModel = state.valueOrNull;
        if (currentModel == null) return;
        // 중복 추가 방지
        if (currentModel.posts.any((p) => p.postId == next.postId)) return;

        final updatedPosts = [next, ...currentModel.posts];
        state = AsyncData(currentModel.copyWith(posts: updatedPosts));
      }
    });

    // update된 post가 있으면 PostListState의 posts를 업데이트
    ref.listen<PostDisplay?>(postUpdatedEventProvider, (previous, next) {
      if (next != null) {
        final currentModel = state.valueOrNull;
        if (currentModel == null) return;

        final updatedList = currentModel.posts.map((post) {
          return post.postId == next.postId ? next : post;
        }).toList();

        // 교체된 리스트로 상태 업데이트
        state = AsyncData(currentModel.copyWith(posts: updatedList));
      }
    });

    // update된 post가 있으면 PostListState의 posts를 업데이트
    ref.listen<String?>(postDeletedEventProvider, (previous, deletedPostId) {
      if (deletedPostId != null) {
        final currentModel = state.valueOrNull;
        if (currentModel == null) return;

        final updatedList = currentModel.posts.where((post) {
          return post.postId != deletedPostId;
        }).toList();

        // 교체된 리스트로 상태 업데이트
        state = AsyncData(currentModel.copyWith(posts: updatedList));

        _fetchOnePostToRefill();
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
      // username과 avatarUrl을 새로운 정보로 업데이트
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
}
