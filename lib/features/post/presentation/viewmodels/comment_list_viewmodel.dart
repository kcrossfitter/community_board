import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/usecases/create_comment_usecase.dart';
import '../../domain/usecases/get_comments_usecase.dart';
import '../../domain/usecases/update_comment_usecase.dart';
import '../providers/post_dependency_providers.dart';
import '../providers/post_event_provider.dart';
import '../state_models/comment_list_state_model.dart';

part 'comment_list_viewmodel.g.dart';

const _commentPageSize = 5;

@riverpod
class CommentListViewModel extends _$CommentListViewModel {
  @override
  FutureOr<CommentListStateModel> build(String postId) async {
    final getCommentsUseCase = ref.read(getCommentsUseCaseProvider);
    final result = await getCommentsUseCase(
      GetCommentsParams(postId: postId, offset: 0, limit: _commentPageSize),
    );

    return result.fold(
      (failure) => throw failure,
      (comments) => CommentListStateModel(
        comments: comments,
        hasReachedMax: comments.length < _commentPageSize,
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

    final getCommentsUseCase = ref.read(getCommentsUseCaseProvider);
    final result = await getCommentsUseCase(
      GetCommentsParams(
        postId: postId,
        offset: initialModel.comments.length,
        limit: _commentPageSize,
      ),
    );

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    result.fold(
      (failure) {
        // pagination 실패 시: transientFailure를 통해 스낵바 에러 표시
        state = AsyncData(
          latestModel.copyWith(
            isFetchingNextPage: false,
            transientFailure: () => failure,
          ),
        );
      },
      (newComments) {
        state = AsyncData(
          latestModel.copyWith(
            comments: [...latestModel.comments, ...newComments],
            hasReachedMax: newComments.length < _commentPageSize,
            isFetchingNextPage: false,
          ),
        );
      },
    );
  }

  Future<void> addComment(String content) async {
    final initialModel = state.valueOrNull;
    if (initialModel == null) return;

    state = AsyncData(
      initialModel.copyWith(isSubmitting: true, transientFailure: () => null),
    );
    final createCommentUseCase = ref.read(createCommentUseCaseProvider);
    final result = await createCommentUseCase(
      CreateCommentParams(postId: postId, content: content),
    );

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    await result.fold(
      (failure) {
        state = AsyncData(
          latestModel.copyWith(
            isSubmitting: false,
            transientFailure: () => failure,
          ),
        );
      },
      (newComment) async {
        // 성공 후 상태 업데이트
        final updatedComments = [newComment, ...latestModel.comments];
        state = AsyncData(
          latestModel.copyWith(
            isSubmitting: false,
            comments: updatedComments,
            transientFailure: () => null,
          ),
        );

        // event 버스 전파
        // ✨ 댓글 추가 성공 후, 변경된 post 정보를 가져와서 앱 전체에 알립니다.
        final getPostDetailUseCase = ref.read(getPostDetailUseCaseProvider);
        final postResult = await getPostDetailUseCase(postId);
        postResult.fold(
          (l) => null, // 실패하면 다음 기회에..
          (updatedPost) => // 모든 리스너들에게 최신 PostDisplay 객체를 전달합니다.
              ref.read(postUpdatedEventProvider.notifier).update(updatedPost),
        );
      },
    );
  }

  Future<void> deleteComment(String commentId) async {
    final initialModel = state.valueOrNull;
    if (initialModel == null || initialModel.submittingCommentId != null) {
      return;
    }

    state = AsyncData(
      initialModel.copyWith(submittingCommentId: () => commentId),
    );

    await Future.delayed(const Duration(seconds: 1));

    final deleteCommentUseCase = ref.read(deleteCommentUseCaseProvider);
    final result = await deleteCommentUseCase(commentId);

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    await result.fold(
      (failure) {
        state = AsyncData(
          latestModel.copyWith(
            submittingCommentId: () => null,
            transientFailure: () => failure,
          ),
        );
      },
      (_) async {
        // 성공 후 상태 업데이트

        final updatedComments = latestModel.comments
            .where((c) => c.id != commentId)
            .toList();
        state = AsyncData(
          latestModel.copyWith(
            comments: updatedComments,
            submittingCommentId: () => null,
            transientFailure: () => null,
          ),
        );

        // 3. 데이터 일관성 (후속): 빈자리 채우기
        //    await를 사용하지 않고 호출하여 UI 갱신을 막지 않음
        unawaited(_fetchOneCommentToRefill());

        // 이벤트 버스 전파
        final getPostDetailUseCase = ref.read(getPostDetailUseCaseProvider);
        final postResult = await getPostDetailUseCase(postId);
        postResult.fold(
          (l) => null,
          (updatedPost) =>
              ref.read(postUpdatedEventProvider.notifier).update(updatedPost),
        );
      },
    );
  }

  Future<void> editComment({
    required String commentId,
    required String newContent,
  }) async {
    final initialModel = state.valueOrNull;
    if (initialModel == null || initialModel.submittingCommentId != null) {
      return;
    }

    state = AsyncData(
      initialModel.copyWith(submittingCommentId: () => commentId),
    );

    final updateCommentUseCase = ref.read(updateCommentUseCaseProvider);
    final result = await updateCommentUseCase(
      UpdateCommentParams(commentId: commentId, newContent: newContent),
    );

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    result.fold(
      (failure) {
        state = AsyncData(
          latestModel.copyWith(
            submittingCommentId: () => null,
            transientFailure: () => failure,
          ),
        );
      },
      (updatedComment) {
        // 성공 후 상태 업데이트
        final updatedList = latestModel.comments.map((comment) {
          return comment.id == updatedComment.id ? updatedComment : comment;
        }).toList();
        state = AsyncData(
          latestModel.copyWith(
            comments: updatedList,
            submittingCommentId: () => null,
            transientFailure: () => null,
          ),
        );
      },
    );
  }

  Future<void> _fetchOneCommentToRefill() async {
    final initialModel = state.valueOrNull;
    if (initialModel == null ||
        initialModel.hasReachedMax ||
        initialModel.isFetchingNextPage) {
      return;
    }

    final getCommentsUseCase = ref.read(getCommentsUseCaseProvider);
    final result = await getCommentsUseCase(
      // 현재 댓글 목록의 길이를 offset으로, limit은 1로 설정하여 다음 댓글 하나만 요청
      GetCommentsParams(
        postId: postId, // family provider의 postId 사용
        offset: initialModel.comments.length,
        limit: 1,
      ),
    );

    final latestModel = state.valueOrNull;
    if (latestModel == null) return;

    result.fold(
      (failure) {
        // 여기서의 실패는 치명적이지 않으므로, 현재 상태는 유지하고 에러만 알림
        state = AsyncData(
          latestModel.copyWith(transientFailure: () => failure),
        );
      },
      (newComments) {
        if (newComments.isNotEmpty) {
          state = AsyncData(
            latestModel.copyWith(
              comments: [...latestModel.comments, ...newComments],
            ),
          );
        } else {
          // 새로 가져온 댓글이 없다면, 이제 마지막 페이지에 도달한 것임
          state = AsyncData(latestModel.copyWith(hasReachedMax: true));
        }
      },
    );
  }

  /// UI(listener)에서 snackbar를 보여준 후 호출하여 에러 상태를 초기화하는 메소드
  void clearTransientFailure() {
    final currentModel = state.valueOrNull;
    if (currentModel != null && currentModel.transientFailure != null) {
      state = AsyncData(currentModel.copyWith(transientFailure: () => null));
    }
  }
}
