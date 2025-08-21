import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/comment_list_viewmodel.dart';

class CommentInputField extends ConsumerStatefulWidget {
  const CommentInputField({
    super.key,
    required this.postId,
    required this.scrollController,
  });

  final String postId;
  final ScrollController scrollController;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CommentInputFieldState();
}

class _CommentInputFieldState extends ConsumerState<CommentInputField> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitComment() {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    ref
        .read(commentListViewModelProvider(widget.postId).notifier)
        .addComment(content);

    // if (mounted) {
    // BLoC 버전처럼 스크롤을 맨 위로 이동

    // await widget.scrollController.animateTo(
    //   0,
    //   duration: const Duration(milliseconds: 300),
    //   curve: Curves.easeOut,
    // );
    // _commentController.clear();
    // FocusScope.of(context).unfocus();
    // }

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) widget.scrollController.jumpTo(0);
    });
    // await widget.scrollController.animateTo(
    //   0,
    //   duration: const Duration(milliseconds: 300),
    //   curve: Curves.easeOut,
    // );
    _commentController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(
      commentListViewModelProvider(
        widget.postId,
      ).select((value) => value.valueOrNull?.isSubmitting ?? false),
    );

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
          color: Theme.of(context).cardColor,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                decoration: const InputDecoration(
                  hintText: 'Add a comment...',
                  border: InputBorder.none,
                ),
                enabled: !isSubmitting,
                onSubmitted: isSubmitting ? null : (_) => _submitComment(),
              ),
            ),
            isSubmitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: Padding(
                      padding: EdgeInsets.all(2.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    onPressed: _submitComment,
                    icon: const Icon(Icons.send),
                  ),
          ],
        ),
      ),
    );
  }
}
