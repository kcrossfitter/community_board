import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../post/domain/entities/post_display.dart';
import '../../../post/presentation/providers/post_event_provider.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/profile_event_provider.dart';
import '../providers/search_dependency_providers.dart';
import '../states/search_state_model.dart';

part 'search_viewmodel.g.dart';

@riverpod
class SearchViewmodel extends _$SearchViewmodel {
  final _queryController = StreamController<String>();

  @override
  SearchStateModel build() {
    final searchSubscription = _queryController.stream
        .debounce(const Duration(milliseconds: 500))
        .switchMap(_executeSearch)
        .listen((newState) {
          state = newState;
        });

    ref.onDispose(() {
      _queryController.close();
      searchSubscription.cancel();
    });

    _listenToPostEvents();
    _listenToProfileEvents();

    return const SearchStateModel();
  }

  void onQueryChanged(String query) {
    // 즉시 UI에 검색어 반영
    state = state.copyWith(query: query);
    _queryController.add(query);
  }

  void onTabChanged(int tabIndex) {
    state = state.copyWith(currentTabIndex: tabIndex);
    if (state.query.trim().isNotEmpty) {
      _queryController.add(state.query);
    }
  }

  Stream<SearchStateModel> _executeSearch(String query) async* {
    final trimmedQuery = query.trim();
    final prevModel = state;

    if (trimmedQuery.isEmpty) {
      yield prevModel.copyWith(
        status: SearchStateModelStatus.success,
        users: [],
        posts: [],
      );
      return;
    }

    // loading 상태 yield
    yield prevModel.copyWith(
      status: SearchStateModelStatus.loadInProgress,
      isUserLoading: prevModel.currentTabIndex == 0,
      isPostLoading: prevModel.currentTabIndex == 1,
    );

    // loading 상태가 반영된 최신 모델
    final loadingModel = state;

    if (loadingModel.currentTabIndex == 0) {
      final usecase = ref.read(searchUsersUseCaseProvider);
      final result = await usecase(trimmedQuery);
      yield result.fold(
        (f) => loadingModel.copyWith(
          status: SearchStateModelStatus.failure,
          failure: () => f,
          isUserLoading: false,
        ),
        (u) => loadingModel.copyWith(
          status: SearchStateModelStatus.success,
          users: u,
          isUserLoading: false,
          failure: () => null,
        ),
      );
    } else {
      if (trimmedQuery.length < 2) {
        yield loadingModel.copyWith(
          status: SearchStateModelStatus.success,
          posts: [],
          isPostLoading: false,
        );
        return;
      }
      final usecase = ref.read(searchPostsUseCaseProvider);
      final result = await usecase(trimmedQuery);
      yield result.fold(
        (f) => loadingModel.copyWith(
          status: SearchStateModelStatus.failure,
          failure: () => f,
          isPostLoading: false,
        ),
        (p) => loadingModel.copyWith(
          status: SearchStateModelStatus.success,
          posts: p,
          isPostLoading: false,
          failure: () => null,
        ),
      );
    }
  }

  void _listenToPostEvents() {
    ref.listen<PostDisplay?>(postUpdatedEventProvider, (previous, updatedPost) {
      if (updatedPost == null || state.posts.isEmpty) return;

      final newPosts = state.posts.map((post) {
        if (post.postId == updatedPost.postId) {
          return updatedPost;
        }
        return post;
      }).toList();

      state = state.copyWith(posts: newPosts);
    });

    ref.listen<String?>(postDeletedEventProvider, (_, deletedPostId) {
      if (deletedPostId == null || state.posts.isEmpty) return;

      final newPosts = state.posts
          .where((post) => post.postId != deletedPostId)
          .toList();

      state = state.copyWith(posts: newPosts);
    });
  }

  void _listenToProfileEvents() {
    ref.listen<Profile?>(profileUpdatedEventProvider, (_, updatedProfile) {
      if (updatedProfile == null) return;

      bool userListChanged = false;
      final newUsers = state.users.map((user) {
        if (user.id == updatedProfile.id) {
          userListChanged = true;
          return updatedProfile;
        }
        return user;
      }).toList();

      bool postListChanged = false;
      final newPosts = state.posts.map((post) {
        if (post.authorId == updatedProfile.id) {
          postListChanged = true;
          return post.copyWith(
            authorUsername: updatedProfile.username,
            authorAvatarUrl: () => updatedProfile.avatarUrl,
          );
        }
        return post;
      }).toList();

      // 변경이 있을 때만 상태 업데이트
      if (userListChanged || postListChanged) {
        state = state.copyWith(users: newUsers, posts: newPosts);
      }
    });
  }
}

// @riverpod
// class SearchViewModel extends _$SearchViewModel {
//   @override
//   FutureOr<List<PostDisplay>> build() async {
//     ref.listen<PostDisplay?>(postUpdatedEventProvider, (previous, updatedPost) {
//       if (updatedPost == null) return;

//       final currentState = state.valueOrNull;
//       if (currentState == null) return;

//       final updatedList = currentState.map((post) {
//         if (post.postId == updatedPost.postId) {
//           return updatedPost;
//         }
//         return post;
//       }).toList();

//       state = AsyncData(updatedList);
//     });

//     ref.listen<String?>(postDeletedEventProvider, (previous, deletedPostId) {
//       if (deletedPostId == null) return;

//       final currentState = state.valueOrNull;
//       if (currentState == null) return;

//       final updatedList = currentState
//           .where((post) => post.postId != deletedPostId)
//           .toList();

//       state = AsyncData(updatedList);
//     });

//     // Profile update event 구독
//     ref.listen<Profile?>(profileUpdatedEventProvider, (
//       previous,
//       updatedProfile,
//     ) {
//       if (updatedProfile == null) return;
//       final currentState = state.valueOrNull;
//       if (currentState == null) return;

//       // 현재 목록에 있는 게시물 중, authorId가 일치하는 게시물을 찾아
//       // username과 avatarUrl을 새로운 정보로 업데이트
//       final newPosts = currentState.map((post) {
//         if (post.authorId == updatedProfile.id) {
//           return post.copyWith(
//             authorUsername: updatedProfile.username,
//             authorAvatarUrl: () => updatedProfile.avatarUrl,
//           );
//         }
//         return post;
//       }).toList();

//       // 갱신된 목록으로 상태 업데이트
//       state = AsyncData(newPosts);
//     });

//     return [];
//   }

//   Future<void> search(String query) async {
//     // 1. 로딩 상태 설정
//     state = const AsyncLoading();
//     // 2. Usecase 실행
//     final searchUseCase = ref.read(searchPostsUseCaseProvider);
//     final result = await searchUseCase(query);
//     // 3. 결과에 따른 상태 업데이트
//     result.fold(
//       (failure) {
//         state = AsyncError(failure, StackTrace.current);
//       },
//       (posts) {
//         state = AsyncData(posts);
//       },
//     );
//   }

//   void clear() {
//     state = const AsyncData([]);
//   }
// }
