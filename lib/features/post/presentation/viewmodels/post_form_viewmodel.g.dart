// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_form_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$postFormViewModelHash() => r'dbe2db2c48de3c50b93dde9740507431da7184ed';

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

abstract class _$PostFormViewModel
    extends BuildlessAutoDisposeAsyncNotifier<PostDisplay?> {
  late final String? postId;

  FutureOr<PostDisplay?> build(String? postId);
}

/// See also [PostFormViewModel].
@ProviderFor(PostFormViewModel)
const postFormViewModelProvider = PostFormViewModelFamily();

/// See also [PostFormViewModel].
class PostFormViewModelFamily extends Family<AsyncValue<PostDisplay?>> {
  /// See also [PostFormViewModel].
  const PostFormViewModelFamily();

  /// See also [PostFormViewModel].
  PostFormViewModelProvider call(String? postId) {
    return PostFormViewModelProvider(postId);
  }

  @override
  PostFormViewModelProvider getProviderOverride(
    covariant PostFormViewModelProvider provider,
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
  String? get name => r'postFormViewModelProvider';
}

/// See also [PostFormViewModel].
class PostFormViewModelProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<PostFormViewModel, PostDisplay?> {
  /// See also [PostFormViewModel].
  PostFormViewModelProvider(String? postId)
    : this._internal(
        () => PostFormViewModel()..postId = postId,
        from: postFormViewModelProvider,
        name: r'postFormViewModelProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$postFormViewModelHash,
        dependencies: PostFormViewModelFamily._dependencies,
        allTransitiveDependencies:
            PostFormViewModelFamily._allTransitiveDependencies,
        postId: postId,
      );

  PostFormViewModelProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.postId,
  }) : super.internal();

  final String? postId;

  @override
  FutureOr<PostDisplay?> runNotifierBuild(
    covariant PostFormViewModel notifier,
  ) {
    return notifier.build(postId);
  }

  @override
  Override overrideWith(PostFormViewModel Function() create) {
    return ProviderOverride(
      origin: this,
      override: PostFormViewModelProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<PostFormViewModel, PostDisplay?>
  createElement() {
    return _PostFormViewModelProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PostFormViewModelProvider && other.postId == postId;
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
mixin PostFormViewModelRef
    on AutoDisposeAsyncNotifierProviderRef<PostDisplay?> {
  /// The parameter `postId` of this provider.
  String? get postId;
}

class _PostFormViewModelProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<PostFormViewModel, PostDisplay?>
    with PostFormViewModelRef {
  _PostFormViewModelProviderElement(super.provider);

  @override
  String? get postId => (origin as PostFormViewModelProvider).postId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
