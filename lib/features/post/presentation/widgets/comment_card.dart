import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/config/router/route_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../profile/presentation/viewmodels/profile_viewmodel.dart';
import '../../domain/entities/comment_display.dart';
import '../viewmodels/comment_list_viewmodel.dart';

class CommentCard extends ConsumerWidget {
  const CommentCard({super.key, required this.comment});

  final CommentDisplay comment;

  void _showEditCommentDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return _EditCommentDialog(comment: comment);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserProfile = ref.watch(profileViewModelProvider).valueOrNull;
    final bool canEdit = currentUserProfile?.id == comment.authorId;
    final bool canDelete = canEdit || (currentUserProfile?.role == Roles.admin);

    final isSubmitting = ref.watch(
      commentListViewModelProvider(
        comment.postId,
      ).select((value) => value.valueOrNull?.submittingCommentId == comment.id),
    );

    if (isSubmitting) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              if (currentUserProfile?.id != comment.authorId) {
                context.pushNamed(
                  RouteNames.userDetail,
                  pathParameters: {'userId': comment.authorId},
                );
              }
            },
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey.shade300,
              child: comment.authorAvatarUrl == null
                  ? const Icon(Icons.person, size: 18, color: Colors.white)
                  : ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: comment.authorAvatarUrl!,
                        placeholder: (context, url) =>
                            const CircularProgressIndicator(strokeWidth: 2),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error_outline, size: 18),
                        fit: BoxFit.cover,
                        width: 36, // radius * 2
                        height: 36, // radius * 2
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.authorUsername,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('MM-dd HH:mm').format(comment.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),

                const SizedBox(height: 4),
                Text(comment.content),
              ],
            ),
          ),

          if (canEdit)
            IconButton(
              onPressed: () => _showEditCommentDialog(context, ref),
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),

          //--- 삭제 버튼 추가 ---
          if (canDelete)
            IconButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirm Deletion'),
                    content: const Text(
                      'Are you sure you want to delete this comment?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await ref
                      .read(
                        commentListViewModelProvider(comment.postId).notifier,
                      )
                      .deleteComment(comment.id);
                }
              },
              icon: const Icon(Icons.delete_forever_outlined, size: 20),
            ),
        ],
      ),
    );
  }
}

// ✨ --- 다이얼로그를 위한 별도의 StatefulWidget 추가 --- ✨
class _EditCommentDialog extends ConsumerStatefulWidget {
  const _EditCommentDialog({required this.comment});
  final CommentDisplay comment;

  @override
  ConsumerState<_EditCommentDialog> createState() => __EditCommentDialogState();
}

class __EditCommentDialogState extends ConsumerState<_EditCommentDialog> {
  late final TextEditingController _textController;
  bool _isSaveEnabled = true;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.comment.content);
    // 텍스트 필드의 내용이 변경될 때마다 _updateSaveButtonState 함수를 호출합니다.
    _textController.addListener(_updateSaveButtonState);
  }

  void _updateSaveButtonState() {
    // 현재 텍스트가 비어있지 않고, 기존 내용과 다를 때만 저장 버튼을 활성화합니다.
    final isNotEmpty = _textController.text.trim().isNotEmpty;
    final isChanged = _textController.text != widget.comment.content;
    setState(() {
      _isSaveEnabled = isNotEmpty && isChanged;
    });
  }

  @override
  void dispose() {
    _textController.removeListener(_updateSaveButtonState);
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // 버튼이 비활성화 상태이면 아무것도 하지 않습니다.
    if (!_isSaveEnabled) return;

    final newContent = _textController.text.trim();

    // updateComment를 호출합니다.
    await ref
        .read(commentListViewModelProvider(widget.comment.postId).notifier)
        .editComment(commentId: widget.comment.id, newContent: newContent);

    // context.mounted 체크 후 다이얼로그를 닫습니다.
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Comment'),
      content: TextField(
        controller: _textController,
        autofocus: true,
        maxLines: null, // 여러 줄 입력 가능
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          // _isSaveEnabled 상태에 따라 onPressed 콜백을 null 또는 _submit으로 설정합니다.
          // onPressed가 null이면 버튼은 비활성화됩니다.
          onPressed: _isSaveEnabled ? _submit : null,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
