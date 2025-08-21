import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_providers.dart';
import '../../data/datasources/post_remote_data_source.dart';
import '../../data/datasources/supabase_post_remote_data_source.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/create_comment_usecase.dart';
import '../../domain/usecases/create_post_usecase.dart';
import '../../domain/usecases/delete_comment_usecase.dart';
import '../../domain/usecases/delete_post_folder_usecase.dart';
import '../../domain/usecases/delete_post_usecase.dart';
import '../../domain/usecases/get_comments_usecase.dart';
import '../../domain/usecases/get_my_posts_usecase.dart';
import '../../domain/usecases/get_post_detail_usecase.dart';
import '../../domain/usecases/get_posts_usecase.dart';
import '../../domain/usecases/toggle_like_usecase.dart';
import '../../domain/usecases/update_comment_usecase.dart';
import '../../domain/usecases/update_post_usecase.dart';
import '../../domain/usecases/upload_post_image_usecase.dart';

part 'post_dependency_providers.g.dart';

@riverpod
PostRemoteDataSource postRemoteDataSource(Ref ref) {
  return SupabasePostRemoteDataSource(
    supabaseClient: ref.watch(supabaseClientProvider),
  );
}

@riverpod
PostRepository postRepository(Ref ref) {
  return PostRepositoryImpl(
    postRemoteDataSource: ref.watch(postRemoteDataSourceProvider),
  );
}

@riverpod
GetPostsUseCase getPostsUseCase(Ref ref) {
  return GetPostsUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
CreatePostUseCase createPostUseCase(Ref ref) {
  return CreatePostUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
UploadPostImageUseCase uploadPostImageUseCase(Ref ref) {
  return UploadPostImageUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
GetPostDetailUseCase getPostDetailUseCase(Ref ref) {
  return GetPostDetailUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
GetCommentsUseCase getCommentsUseCase(Ref ref) {
  return GetCommentsUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
DeletePostUseCase deletePostUseCase(Ref ref) {
  return DeletePostUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
DeletePostFolderUseCase deletePostFolderUseCase(Ref ref) {
  return DeletePostFolderUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
UpdatePostUseCase updatePostUseCase(Ref ref) {
  return UpdatePostUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
CreateCommentUseCase createCommentUseCase(Ref ref) {
  return CreateCommentUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
DeleteCommentUseCase deleteCommentUseCase(Ref ref) {
  return DeleteCommentUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
UpdateCommentUseCase updateCommentUseCase(Ref ref) {
  return UpdateCommentUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
ToggleLikeUseCase toggleLikeUseCase(Ref ref) {
  return ToggleLikeUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
GetMyPostsUseCase getMyPostsUseCase(Ref ref) {
  return GetMyPostsUseCase(postRepository: ref.watch(postRepositoryProvider));
}
