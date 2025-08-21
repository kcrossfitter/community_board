import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/post_display.dart';
import '../../domain/usecases/create_post_usecase.dart';
import '../../domain/usecases/update_post_usecase.dart';
import '../../domain/usecases/upload_post_image_usecase.dart';
import '../providers/post_dependency_providers.dart';
import '../providers/post_event_provider.dart';

part 'post_form_viewmodel.g.dart';

@riverpod
class PostFormViewModel extends _$PostFormViewModel {
  Object? _key;

  @override
  FutureOr<PostDisplay?> build(String? postId) async {
    _key = Object();
    ref.onDispose(() => _key = null);

    if (postId == null) {
      // 생성 모드: 초기 데이터 없음
      return null;
    } else {
      // 수정 모드: postId로 기존 게시물 데이터를 가져와 UI에 전달
      final getPostDetailUseCase = ref.read(getPostDetailUseCaseProvider);
      final result = await getPostDetailUseCase(postId);
      return result.fold((failure) => throw failure, (post) => post);
    }
  }

  Future<void> submit({
    PostDisplay? originalPost,
    required String title,
    required String content,
    File? imageFile,
    bool imageWasRemoved = false,
  }) async {
    state = const AsyncLoading();
    final capturedKey = _key;

    if (originalPost != null) {
      await _updatePost(
        capturedKey: capturedKey,
        originalPost: originalPost,
        newTitle: title,
        newContent: content,
        newImageFile: imageFile,
        imageWasRemoved: imageWasRemoved,
      );
    } else {
      await _createPost(
        capturedKey: capturedKey,
        title: title,
        content: content,
        imageFile: imageFile,
      );
    }
  }

  Future<void> _createPost({
    required Object? capturedKey,
    required String title,
    required String content,
    File? imageFile,
  }) async {
    final postId = const Uuid().v4();
    String? imageUrl;

    if (imageFile != null) {
      final uploadUseCase = ref.read(uploadPostImageUseCaseProvider);
      final result = await uploadUseCase(
        UploadPostImageParams(image: imageFile, postId: postId),
      );
      final success = result.fold(
        (failure) {
          // 이미지 업로드 실패 시, state를 error로 설정하고 false 반환
          if (capturedKey == _key) {
            state = AsyncError(failure, StackTrace.current);
          }
          return false;
        },
        (url) {
          // 성공 시, imageUrl 변수에 값을 할당하고 true 반환
          imageUrl = url;
          return true;
        },
      );

      // image upload에 실패했다면 여기서 함수 실행 중단
      if (!success) return;
    }

    // image upload가 필요 없거나 성공했을 경우, 게시물 생성 로직 계속 진행
    final createPostUseCase = ref.read(createPostUseCaseProvider);
    final result = await createPostUseCase(
      CreatePostParams(
        postId: postId,
        title: title,
        content: content,
        imageUrl: imageUrl,
      ),
    );

    result.fold(
      (f) {
        if (capturedKey == _key) {
          state = AsyncError(f, StackTrace.current);
        }
      },
      (newPost) {
        ref.read(postCreatedEventProvider.notifier).notify(newPost);
        if (capturedKey == _key) {
          state = const AsyncData(null);
        }
      },
    );
  }

  Future<void> _updatePost({
    required Object? capturedKey,
    required PostDisplay originalPost,
    required String newTitle,
    required String newContent,
    File? newImageFile,
    required bool imageWasRemoved,
  }) async {
    final updateUseCase = ref.read(updatePostUseCaseProvider);
    final result = await updateUseCase(
      UpdatePostParams(
        originalPost: originalPost,
        newTitle: newTitle,
        newContent: newContent,
        newImageFile: newImageFile,
        imageWasRemoved: imageWasRemoved,
      ),
    );

    result.fold(
      (f) {
        if (capturedKey == _key) {
          state = AsyncError(f, StackTrace.current);
        }
      },
      (updatedPost) {
        ref.read(postUpdatedEventProvider.notifier).update(updatedPost);
        if (capturedKey == _key) {
          state = AsyncData(updatedPost);
        }
      },
    );
  }
}
