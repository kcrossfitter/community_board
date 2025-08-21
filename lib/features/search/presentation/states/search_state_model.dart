import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../post/domain/entities/post_display.dart';
import '../../../profile/domain/entities/profile.dart';

enum SearchStateModelStatus { initial, loadInProgress, success, failure }

class SearchStateModel extends Equatable {
  const SearchStateModel({
    this.status = SearchStateModelStatus.initial,
    this.users = const [],
    this.posts = const [],
    this.query = '',
    this.currentTabIndex = 0,
    this.isUserLoading = false,
    this.isPostLoading = false,
    this.failure,
  });

  final SearchStateModelStatus status;
  final List<Profile> users;
  final List<PostDisplay> posts;
  final String query;
  final int currentTabIndex;
  final bool isUserLoading;
  final bool isPostLoading;
  final Failure? failure;

  @override
  List<Object?> get props {
    return [
      status,
      users,
      posts,
      query,
      currentTabIndex,
      isUserLoading,
      isPostLoading,
      failure,
    ];
  }

  SearchStateModel copyWith({
    SearchStateModelStatus? status,
    List<Profile>? users,
    List<PostDisplay>? posts,
    String? query,
    int? currentTabIndex,
    bool? isUserLoading,
    bool? isPostLoading,
    Failure? Function()? failure,
  }) {
    return SearchStateModel(
      status: status ?? this.status,
      users: users ?? this.users,
      posts: posts ?? this.posts,
      query: query ?? this.query,
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
      isUserLoading: isUserLoading ?? this.isUserLoading,
      isPostLoading: isPostLoading ?? this.isPostLoading,
      failure: failure != null ? failure() : this.failure,
    );
  }
}
