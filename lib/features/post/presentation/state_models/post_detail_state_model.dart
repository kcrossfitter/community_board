import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/post_display.dart';

class PostDetailStateModel extends Equatable {
  const PostDetailStateModel({
    required this.post,
    this.transientFailure,
    this.isSubmitting = false,
    this.deletionSuccess = false,
  });

  final PostDisplay post;
  final Failure? transientFailure;
  final bool isSubmitting;
  final bool deletionSuccess;

  @override
  List<Object?> get props => [
    post,
    transientFailure,
    isSubmitting,
    deletionSuccess,
  ];

  PostDetailStateModel copyWith({
    PostDisplay? post,
    Failure? Function()? transientFailure,
    bool? isSubmitting,
    bool? deletionSuccess,
  }) {
    return PostDetailStateModel(
      post: post ?? this.post,
      transientFailure: transientFailure != null
          ? transientFailure()
          : this.transientFailure,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      deletionSuccess: deletionSuccess ?? this.deletionSuccess,
    );
  }
}
