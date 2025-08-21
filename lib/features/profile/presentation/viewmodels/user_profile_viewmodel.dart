import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/profile.dart';
import '../providers/profile_dependency_providers.dart';

part 'user_profile_viewmodel.g.dart';

@riverpod
FutureOr<Profile> userProfileViewModel(Ref ref, String userId) async {
  final getProfileUseCase = ref.read(getProfileUseCaseProvider);
  final result = await getProfileUseCase(userId);

  return result.fold((failure) => throw failure, (profile) => profile);
}
