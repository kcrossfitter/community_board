import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/post_display.dart';

class PostListStateModel extends Equatable {
  const PostListStateModel({
    this.posts = const [],
    this.hasReachedMax = false,
    this.isFetchingNextPage = false,
    this.transientFailure,
    this.scrollToTop = false,
  });

  final List<PostDisplay> posts;
  final bool hasReachedMax; // 더 이상 불러올 데이터가 없는지 여부
  final bool isFetchingNextPage;
  final Failure? transientFailure;
  final bool scrollToTop;

  @override
  List<Object?> get props => [
    posts,
    hasReachedMax,
    isFetchingNextPage,
    transientFailure,
    scrollToTop,
  ];

  PostListStateModel copyWith({
    List<PostDisplay>? posts,
    bool? hasReachedMax,
    bool? isFetchingNextPage,
    Failure? Function()? transientFailure,
    bool? scrollToTop,
  }) {
    return PostListStateModel(
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isFetchingNextPage: isFetchingNextPage ?? this.isFetchingNextPage,
      transientFailure: transientFailure != null
          ? transientFailure()
          : this.transientFailure,
      scrollToTop: scrollToTop ?? this.scrollToTop,
    );
  }
}
