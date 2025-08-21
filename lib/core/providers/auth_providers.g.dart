// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$authStateStreamHash() => r'bcd7bf3853fef75ef62bc4f361b2339be6f71651';

/// See also [authStateStream].
@ProviderFor(authStateStream)
final authStateStreamProvider = StreamProvider<User?>.internal(
  authStateStream,
  name: r'authStateStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$authStateStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AuthStateStreamRef = StreamProviderRef<User?>;
String _$authEventFlagHash() => r'92557d4e48a0344074607963f5569ded2269dd26';

/// See also [AuthEventFlag].
@ProviderFor(AuthEventFlag)
final authEventFlagProvider = NotifierProvider<AuthEventFlag, bool>.internal(
  AuthEventFlag.new,
  name: r'authEventFlagProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$authEventFlagHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AuthEventFlag = Notifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
