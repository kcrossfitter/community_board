// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_detail_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$postDetailViewModelHash() =>
    r'04b1f889265e87073daf9b1aa93e3c1d77f75624';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$PostDetailViewModel
    extends BuildlessAutoDisposeAsyncNotifier<PostDetailStateModel> {
  late final String postId;

  FutureOr<PostDetailStateModel> build(String postId);
}

/// See also [PostDetailViewModel].
@ProviderFor(PostDetailViewModel)
const postDetailViewModelProvider = PostDetailViewModelFamily();

/// See also [PostDetailViewModel].
class PostDetailViewModelFamily
    extends Family<AsyncValue<PostDetailStateModel>> {
  /// See also [PostDetailViewModel].
  const PostDetailViewModelFamily();

  /// See also [PostDetailViewModel].
  PostDetailViewModelProvider call(String postId) {
    return PostDetailViewModelProvider(postId);
  }

  @override
  PostDetailViewModelProvider getProviderOverride(
    covariant PostDetailViewModelProvider provider,
  ) {
    return call(provider.postId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'postDetailViewModelProvider';
}

/// See also [PostDetailViewModel].
class PostDetailViewModelProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          PostDetailViewModel,
          PostDetailStateModel
        > {
  /// See also [PostDetailViewModel].
  PostDetailViewModelProvider(String postId)
    : this._internal(
        () => PostDetailViewModel()..postId = postId,
        from: postDetailViewModelProvider,
        name: r'postDetailViewModelProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$postDetailViewModelHash,
        dependencies: PostDetailViewModelFamily._dependencies,
        allTransitiveDependencies:
            PostDetailViewModelFamily._allTransitiveDependencies,
        postId: postId,
      );

  PostDetailViewModelProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.postId,
  }) : super.internal();

  final String postId;

  @override
  FutureOr<PostDetailStateModel> runNotifierBuild(
    covariant PostDetailViewModel notifier,
  ) {
    return notifier.build(postId);
  }

  @override
  Override overrideWith(PostDetailViewModel Function() create) {
    return ProviderOverride(
      origin: this,
      override: PostDetailViewModelProvider._internal(
        () => create()..postId = postId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        postId: postId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    PostDetailViewModel,
    PostDetailStateModel
  >
  createElement() {
    return _PostDetailViewModelProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PostDetailViewModelProvider && other.postId == postId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, postId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin PostDetailViewModelRef
    on AutoDisposeAsyncNotifierProviderRef<PostDetailStateModel> {
  /// The parameter `postId` of this provider.
  String get postId;
}

class _PostDetailViewModelProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          PostDetailViewModel,
          PostDetailStateModel
        >
    with PostDetailViewModelRef {
  _PostDetailViewModelProviderElement(super.provider);

  @override
  String get postId => (origin as PostDetailViewModelProvider).postId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
