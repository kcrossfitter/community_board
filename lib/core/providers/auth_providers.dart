import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_providers.dart';

part 'auth_providers.g.dart';

@Riverpod(keepAlive: true)
Stream<User?> authStateStream(Ref ref) {
  final SupabaseClient supabaseClient = ref.watch(supabaseClientProvider);
  final StreamController<User?> controller = StreamController<User?>();

  // 초기 사용자 정보 발행
  controller.add(supabaseClient.auth.currentUser);

  // 인증 상태 변경 감지
  final authSubscription = supabaseClient.auth.onAuthStateChange.listen(
    (AuthState authState) {
      // ✨ --- 수정된 부분 --- ✨
      // 토큰 갱신 이벤트는 UI에 영향을 주지 않아야 하므로 무시합니다.
      // 실제 로그인/로그아웃/초기 세션 설정 등 의미있는 이벤트에만 반응합니다.
      final event = authState.event;
      if (event == AuthChangeEvent.tokenRefreshed) {
        ref.read(authEventFlagProvider.notifier).markRefreshed();
        return;
      }
      // ✨ --- 여기까지 --- ✨
      // print(
      //   '[Auth-Stream] Event: ${authState.event}, Has Session: ${authState.session != null}',
      // );

      controller.add(authState.session?.user);
    },
    onError: (error, stackTrace) {
      // print('Auth State Stream Error: $error');
      controller.addError(error, stackTrace);
    },
  );

  // Provider가 폐기될 때 스트림 구독 해제 및 컨트롤러 종료
  ref.onDispose(() {
    authSubscription.cancel();
    controller.close();
  });

  return controller.stream.distinct((prev, next) => prev?.id == next?.id);
}

@Riverpod(keepAlive: true)
class AuthEventFlag extends _$AuthEventFlag {
  @override
  bool build() => false;

  void markRefreshed() => state = true;
  void clear() => state = false;
}
