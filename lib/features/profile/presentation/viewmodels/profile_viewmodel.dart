import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/providers/auth_providers.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../auth/presentation/providers/auth_dependency_providers.dart';
import '../../domain/entities/profile.dart';
import '../providers/profile_dependency_providers.dart';
import '../providers/profile_event_provider.dart';

part 'profile_viewmodel.g.dart';

@riverpod
class ProfileViewModel extends _$ProfileViewModel {
  @override
  FutureOr<Profile> build() async {
    ref.listen<Profile?>(profileUpdatedEventProvider, (previous, next) {
      if (next != null && state.valueOrNull?.id == next.id) {
        // 현재 로그인한 유저의 프로필이 업데이트 된 경우에만 새로 고침
        ref.invalidateSelf();
      }
    });

    final user = ref.watch(authStateStreamProvider).valueOrNull;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    final getProfileUseCase = ref.read(getProfileUseCaseProvider);
    final result = await getProfileUseCase(user.id);

    return result.fold((failure) => throw failure, (profile) => profile);
  }

  // ✨ 로그아웃 기능을 ViewModel의 책임으로 이동
  Future<void> logout() async {
    // 올바른 use case provider를 사용
    final logoutUseCase = ref.read(logoutUseCaseProvider);
    await logoutUseCase(const NoParams());
  }
}
