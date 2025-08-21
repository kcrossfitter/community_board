// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_post_list_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$myPostListViewModelHash() =>
    r'59cdb030233f7dca6b4c8b8b968a94c954e2fc2f';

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

abstract class _$MyPostListViewModel
    extends BuildlessAutoDisposeAsyncNotifier<PostListStateModel> {
  late final String userId;

  FutureOr<PostListStateModel> build(String userId);
}

/// See also [MyPostListViewModel].
@ProviderFor(MyPostListViewModel)
const myPostListViewModelProvider = MyPostListViewModelFamily();

/// See also [MyPostListViewModel].
class MyPostListViewModelFamily extends Family<AsyncValue<PostListStateModel>> {
  /// See also [MyPostListViewModel].
  const MyPostListViewModelFamily();

  /// See also [MyPostListViewModel].
  MyPostListViewModelProvider call(String userId) {
    return MyPostListViewModelProvider(userId);
  }

  @override
  MyPostListViewModelProvider getProviderOverride(
    covariant MyPostListViewModelProvider provider,
  ) {
    return call(provider.userId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'myPostListViewModelProvider';
}

/// See also [MyPostListViewModel].
class MyPostListViewModelProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          MyPostListViewModel,
          PostListStateModel
        > {
  /// See also [MyPostListViewModel].
  MyPostListViewModelProvider(String userId)
    : this._internal(
        () => MyPostListViewModel()..userId = userId,
        from: myPostListViewModelProvider,
        name: r'myPostListViewModelProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$myPostListViewModelHash,
        dependencies: MyPostListViewModelFamily._dependencies,
        allTransitiveDependencies:
            MyPostListViewModelFamily._allTransitiveDependencies,
        userId: userId,
      );

  MyPostListViewModelProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  FutureOr<PostListStateModel> runNotifierBuild(
    covariant MyPostListViewModel notifier,
  ) {
    return notifier.build(userId);
  }

  @override
  Override overrideWith(MyPostListViewModel Function() create) {
    return ProviderOverride(
      origin: this,
      override: MyPostListViewModelProvider._internal(
        () => create()..userId = userId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    MyPostListViewModel,
    PostListStateModel
  >
  createElement() {
    return _MyPostListViewModelProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MyPostListViewModelProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MyPostListViewModelRef
    on AutoDisposeAsyncNotifierProviderRef<PostListStateModel> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _MyPostListViewModelProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          MyPostListViewModel,
          PostListStateModel
        >
    with MyPostListViewModelRef {
  _MyPostListViewModelProviderElement(super.provider);

  @override
  String get userId => (origin as MyPostListViewModelProvider).userId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
