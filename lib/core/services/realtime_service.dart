import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/post/domain/entities/post_display.dart';
import '../../features/post/presentation/providers/post_dependency_providers.dart';
import '../providers/supabase_providers.dart';

class RealtimeService {
  RealtimeService(this._ref) {
    _client = _ref.read(supabaseClientProvider);

    _authSubscription = _client.auth.onAuthStateChange.listen((
      AuthState authState,
    ) {
      _handleAuthStateChange(authState);
    });

    if (_client.auth.currentUser != null) {
      subscribe();
    }
  }

  final Ref _ref;
  late final SupabaseClient _client;
  StreamSubscription<AuthState>? _authSubscription;
  RealtimeChannel? _channel;

  final _postController = StreamController<PostDisplay>.broadcast();
  Stream<PostDisplay> get newPostStream => _postController.stream;

  void _handleAuthStateChange(AuthState authState) {
    final event = authState.event;
    final session = authState.session;

    if (event == AuthChangeEvent.signedIn ||
        (event == AuthChangeEvent.initialSession && session != null)) {
      subscribe();
    } else if (event == AuthChangeEvent.signedOut) {
      dispose();
    }
  }

  void subscribe() {
    if (_channel != null) return;

    _channel = _client.channel('public:posts');
    _channel!
        .onPostgresChanges(
          event: PostgresChangeEvent.insert, // 오직 INSERT 이벤트만 감지합니다.
          schema: 'public',
          table: 'posts',
          callback: (PostgresChangePayload payload) async {
            final newPostId = payload.newRecord['id'];
            if (newPostId == null) return;

            final getPostDetailUseCase = _ref.read(
              getPostDetailUseCaseProvider,
            );
            final result = await getPostDetailUseCase(newPostId as String);

            result.fold(
              (failure) {
                // 실패 시 스트림에 에러 전파
                _postController.addError(failure);
              },
              (postDisplay) {
                // 성공 시 스트림에 PostDisplay 객체 추가
                _postController.add(postDisplay);
              },
            );
          },
        )
        .subscribe((RealtimeSubscribeStatus status, Object? error) {
          print('Realtime Channel Status: $status');
          if (error != null) {
            print('Realtime Channel Error: $error');
          }
        });
  }

  Future<void> dispose() async {
    if (_channel != null) {
      await _channel!.unsubscribe();
      await _client.removeChannel(_channel!);
      _channel = null;
    }
  }

  void cancel() {
    _authSubscription?.cancel();
    dispose();
    _postController.close();
  }
}
