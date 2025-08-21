import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/comment_display.dart';

class CommentListStateModel extends Equatable {
  const CommentListStateModel({
    this.comments = const [],
    this.hasReachedMax = false,
    this.isFetchingNextPage = false,
    this.transientFailure,
    this.isSubmitting = false,
    this.submittingCommentId,
  });

  final List<CommentDisplay> comments;
  final bool hasReachedMax;
  final bool isFetchingNextPage;
  final Failure? transientFailure;
  final bool isSubmitting;
  final String? submittingCommentId;

  @override
  List<Object?> get props => [
    comments,
    hasReachedMax,
    isFetchingNextPage,
    transientFailure,
    isSubmitting,
    submittingCommentId,
  ];

  CommentListStateModel copyWith({
    List<CommentDisplay>? comments,
    bool? hasReachedMax,
    bool? isFetchingNextPage,
    Failure? Function()? transientFailure,
    bool? isSubmitting,
    String? Function()? submittingCommentId,
  }) {
    return CommentListStateModel(
      comments: comments ?? this.comments,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isFetchingNextPage: isFetchingNextPage ?? this.isFetchingNextPage,
      transientFailure: transientFailure != null
          ? transientFailure()
          : this.transientFailure,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submittingCommentId: submittingCommentId != null
          ? submittingCommentId()
          : this.submittingCommentId,
    );
  }
}
