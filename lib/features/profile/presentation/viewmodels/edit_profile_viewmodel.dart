import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/profile.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../providers/profile_dependency_providers.dart';
import '../providers/profile_event_provider.dart';

part 'edit_profile_viewmodel.g.dart';

@riverpod
class EditProfileViewModel extends _$EditProfileViewModel {
  Object? _key;

  @override
  FutureOr<void> build() {
    _key = Object();
    ref.onDispose(() => _key = null);
  }

  Future<void> updateProfile({
    required Profile originalProfile,
    required String newUsername,
    File? newAvatarFile,
    bool avatarWasRemoved = false,
  }) async {
    state = const AsyncLoading();
    final capturedKey = _key;

    final updateProfileUseCase = ref.read(updateProfileUseCaseProvider);
    final params = UpdateProfileParams(
      userId: originalProfile.id,
      username: newUsername,
      originalAvatarUrl: originalProfile.avatarUrl,
      newAvatarFile: newAvatarFile,
      avatarWasRemoved: avatarWasRemoved,
    );
    final result = await updateProfileUseCase(params);

    result.fold(
      (failure) {
        if (capturedKey == _key) {
          state = AsyncError(failure, StackTrace.current);
        }
      },
      (updatedProfile) {
        // ✨ 1. 앱 전체에 프로필이 업데이트되었음을 알립니다.
        ref.read(profileUpdatedEventProvider.notifier).notify(updatedProfile);

        // ✨ 2. 자기 자신의 상태는 invalidate하여 최신 정보를 다시 불러옵니다.
        if (capturedKey == _key) {
          state = const AsyncData(null);
        }
      },
    );
  }
}
