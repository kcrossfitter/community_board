// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_event_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$postCreatedEventHash() => r'39963b4cae1b8461b97b1b1917526b0e6c4876c3';

/// PostEventProvider의 역할
/// - Post의 생성, 업데이트, 삭제 이벤트를 broadcasting
/// - Post event에 관심있는 곳에서는 ref.listen을 통해 구독
///
/// Copied from [PostCreatedEvent].
@ProviderFor(PostCreatedEvent)
final postCreatedEventProvider =
    AutoDisposeNotifierProvider<PostCreatedEvent, PostDisplay?>.internal(
      PostCreatedEvent.new,
      name: r'postCreatedEventProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$postCreatedEventHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PostCreatedEvent = AutoDisposeNotifier<PostDisplay?>;
String _$postUpdatedEventHash() => r'9eaf1f2099016e85a16e79d6f55e0c16e352ac10';

/// See also [PostUpdatedEvent].
@ProviderFor(PostUpdatedEvent)
final postUpdatedEventProvider =
    AutoDisposeNotifierProvider<PostUpdatedEvent, PostDisplay?>.internal(
      PostUpdatedEvent.new,
      name: r'postUpdatedEventProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$postUpdatedEventHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PostUpdatedEvent = AutoDisposeNotifier<PostDisplay?>;
String _$postDeletedEventHash() => r'107e4864c94986685635f5ebb134d97e7b7bdc0f';

/// See also [PostDeletedEvent].
@ProviderFor(PostDeletedEvent)
final postDeletedEventProvider =
    AutoDisposeNotifierProvider<PostDeletedEvent, String?>.internal(
      PostDeletedEvent.new,
      name: r'postDeletedEventProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$postDeletedEventHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PostDeletedEvent = AutoDisposeNotifier<String?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
