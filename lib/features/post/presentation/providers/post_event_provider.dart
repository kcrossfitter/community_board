import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/post_display.dart';

part 'post_event_provider.g.dart';

/// PostEventProvider의 역할
/// - Post의 생성, 업데이트, 삭제 이벤트를 broadcasting
/// - Post event에 관심있는 곳에서는 ref.listen을 통해 구독
@riverpod
class PostCreatedEvent extends _$PostCreatedEvent {
  @override
  PostDisplay? build() {
    return null;
  }

  void notify(PostDisplay newPost) {
    state = newPost;
  }
}

@riverpod
class PostUpdatedEvent extends _$PostUpdatedEvent {
  @override
  PostDisplay? build() {
    return null;
  }

  void update(PostDisplay post) {
    state = post;
  }
}

@riverpod
class PostDeletedEvent extends _$PostDeletedEvent {
  @override
  String? build() {
    return null;
  }

  void notify(String postId) {
    state = postId;
  }
}
