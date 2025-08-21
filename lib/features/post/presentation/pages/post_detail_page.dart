import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../profile/presentation/viewmodels/profile_viewmodel.dart';
import '../../domain/entities/post_display.dart';
import '../state_models/comment_list_state_model.dart';
import '../state_models/post_detail_state_model.dart';
import '../viewmodels/comment_list_viewmodel.dart';
import '../viewmodels/post_detail_viewmodel.dart';
import '../widgets/comment_input_field.dart';
import '../widgets/comment_list_view.dart';

class PostDetailPage extends ConsumerStatefulWidget {
  const PostDetailPage({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  final _scrollController = ScrollController();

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
      ref
          .read(commentListViewModelProvider(widget.postId).notifier)
          .fetchNextPage();
    }
  }

  void _showDeleteConfirmDialog() {
    showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Consumer(
          builder: (context, ref, child) {
            // isSubmitting 상태를 watch
            final isSubmitting = ref.watch(
              postDetailViewModelProvider(
                widget.postId,
              ).select((state) => state.valueOrNull?.isSubmitting ?? false),
            );

            return PopScope(
              canPop: !isSubmitting,
              child: AlertDialog(
                title: const Text('Confirm Deletion'),
                content: const Text(
                  'Are you sure you want to delete this post?',
                ),
                actions: [
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () => Navigator.of(dialogContext).pop(),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            final navigator = Navigator.of(context);
                            await ref
                                .read(
                                  postDetailViewModelProvider(
                                    widget.postId,
                                  ).notifier,
                                )
                                .deletePost();
                            navigator.pop();
                          },
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(),
                          )
                        : const Text('Delete'),
                  ),
                ],
              ),
            );
          },
        );
      },
      barrierDismissible:
          ref
              .read(postDetailViewModelProvider(widget.postId))
              .valueOrNull
              ?.isSubmitting !=
          true,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<PostDetailStateModel>>(
      postDetailViewModelProvider(widget.postId),
      (previous, next) {
        final prevState = previous?.valueOrNull;
        final nextState = next.valueOrNull;

        // 1. 삭제 성공 시 (Data -> Loading) 페이지 닫기
        if (prevState?.deletionSuccess == false &&
            nextState?.deletionSuccess == true) {
          if (context.canPop()) context.pop();
          return;
        }
        // 2. 일시적 에러 발생 시 스낵바 표시
        if (prevState?.transientFailure == null &&
            nextState?.transientFailure != null) {
          showErrorSnackbar(
            context,
            message: nextState!.transientFailure!.message,
          );
          ref
              .read(postDetailViewModelProvider(widget.postId).notifier)
              .clearTransientFailure();
        }
      },
    );

    ref.listen<AsyncValue<CommentListStateModel>>(
      commentListViewModelProvider(widget.postId),
      (previous, next) {
        final prevFailure = previous?.valueOrNull?.transientFailure;
        final nextFailure = next.valueOrNull?.transientFailure;

        if (prevFailure == null && nextFailure != null) {
          // showErrorSnackbar는 이미 UiUtils 또는 페이지 내에 구현되어 있을 것입니다.
          showErrorSnackbar(context, message: nextFailure.message);
          // 스낵바를 보여준 후에는 에러 상태를 초기화
          ref
              .read(commentListViewModelProvider(widget.postId).notifier)
              .clearTransientFailure();
        }
      },
    );

    // Watch the PostDetailViewModel using the postId
    final postAsyncValue = ref.watch(
      postDetailViewModelProvider(widget.postId),
    );

    return postAsyncValue.when(
      skipError: true, // 일시적 에러 발생 시에도 data builder를 계속 사용
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) {
        // ✨ --- 최종 완성된 에러 처리 UI --- ✨
        // final errorMessage = error.toString();

        // "삭제됨" 에러 메시지가 포함된 경우, "게시물 없음" 페이지를 그립니다.
        // If the error message contains "deleted", render a "Post Not Found" page.
        // if (errorMessage.contains('deleted')) {
        //   return Scaffold(
        //     appBar: AppBar(title: const Text('Not Found')),
        //     body: Center(
        //       child: Column(
        //         mainAxisAlignment: MainAxisAlignment.center,
        //         children: [
        //           const Text('This post no longer exists.'),
        //           const SizedBox(height: 20),
        //           // 사용자가 직접 이전 페이지로 돌아갈 수 있는 버튼을 제공합니다.
        //           ElevatedButton(
        //             onPressed: () {
        //               // 이제 사용자가 버튼을 눌렀을 때만 pop을 시도하므로,
        //               // canPop()이 true일 확률이 매우 높습니다.
        //               if (context.canPop()) {
        //                 context.pop();
        //               }
        //             },
        //             child: const Text('Go Back'),
        //           ),
        //         ],
        //       ),
        //     ),
        //   );
        // }

        // 초기 로딩 실패 시에만 이 빌더가 호출됨
        final errorMessage = error is Failure
            ? error.message
            : error.toString();

        // 그 외 다른 모든 에러일 경우 (네트워크 에러 등), "재시도" 페이지를 그립니다.
        return Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(errorMessage, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(postDetailViewModelProvider(widget.postId));
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      },
      data: (state) {
        final post = state.post;
        final currentUserProfile = ref
            .watch(profileViewModelProvider)
            .valueOrNull;
        final canModify =
            currentUserProfile?.role == Roles.admin &&
            currentUserProfile?.id == post.authorId;

        return Scaffold(
          appBar: AppBar(
            title: Text(post.title, style: const TextStyle(fontSize: 18)),
            actions: [
              if (canModify)
                IconButton(
                  onPressed: () async {
                    await context.pushNamed(
                      RouteNames.postEdit,
                      pathParameters: {'postId': widget.postId},
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                ),

              if (canModify)
                IconButton(
                  onPressed: _showDeleteConfirmDialog,
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete Post',
                ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(postDetailViewModelProvider(widget.postId));
              ref.invalidate(commentListViewModelProvider(widget.postId));
            },
            child: Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: _buildPostContent(post)),
                      const SliverToBoxAdapter(child: Divider(height: 1)),
                      SliverPadding(
                        padding: const EdgeInsets.all(16.0),
                        sliver: CommentListView(postId: widget.postId),
                      ),
                    ],
                  ),
                ),
                CommentInputField(
                  postId: widget.postId,
                  scrollController: _scrollController,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPostContent(PostDisplay post) {
    final currentUserProfile = ref.watch(profileViewModelProvider).valueOrNull;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              if (currentUserProfile?.id != post.authorId) {
                // userDetail 경로로 이동합니다.
                // navigate to the userDetail route.
                context.pushNamed(
                  RouteNames.userDetail,
                  pathParameters: {'userId': post.authorId},
                );
              }
            },
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.grey.shade300,
                  child: post.authorAvatarUrl == null
                      ? const Icon(Icons.person, size: 22, color: Colors.white)
                      : ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: post.authorAvatarUrl!,
                            placeholder: (context, url) =>
                                const CircularProgressIndicator(strokeWidth: 2),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error_outline, size: 22),
                            fit: BoxFit.cover,
                            width: 44,
                            height: 44,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.authorUsername),
                    Text(
                      DateFormat('yyyy-MM-dd HH:mm').format(post.postCreatedAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: post.imageUrl!,
                  placeholder: (context, url) => AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(color: Colors.grey.shade200),
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.image_not_supported_outlined),
                  fit: BoxFit.cover,
                ),
              ),
            ),

          const SizedBox(height: 24),
          Text(post.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),

          Text(
            post.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              IconButton(
                onPressed: () {
                  ref
                      .read(postDetailViewModelProvider(widget.postId).notifier)
                      .toggleLike();
                },
                icon: Icon(
                  post.currentUserLiked
                      ? Icons.thumb_up
                      : Icons.thumb_up_alt_outlined,
                  color: post.currentUserLiked
                      ? Theme.of(context).primaryColor
                      : null,
                ),
              ),
              Text(post.likesCount.toString()),
              const SizedBox(width: 16),
              const Icon(Icons.mode_comment_outlined, size: 24),
              const SizedBox(width: 12),
              Text(post.commentsCount.toString()),
            ],
          ),
        ],
      ),
    );
  }
}
