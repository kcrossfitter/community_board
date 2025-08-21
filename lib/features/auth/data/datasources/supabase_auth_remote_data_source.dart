import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import 'auth_remote_data_source.dart';

class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  SupabaseAuthRemoteDataSource({required SupabaseClient supabaseClient})
    : _supabaseClient = supabaseClient;

  final SupabaseClient _supabaseClient;

  @override
  Future<User> signup({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final AuthResponse response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
        data: {'username': username, 'role': Roles.user},
      );

      final User? user = response.user;

      if (user == null) {
        throw const AuthException(
          'Registration was successful, '
          'but user information could not be retrieved. (User is null)',
        );
      }

      return user;
    } on AuthException catch (e) {
      throw AuthenticationException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(
        message: 'An unexpected error occurred while signup: ${e.toString()}',
      );
    }
  }

  @override
  Future<User> login({required String email, required String password}) async {
    try {
      final AuthResponse response = await _supabaseClient.auth
          .signInWithPassword(email: email, password: password);

      final User? user = response.user;

      if (user == null) {
        // signInWithPassword가 성공하면 user 객체가 null이 아니어야 합니다.
        // 만약 null이라면, 예상치 못한 상황으로 간주합니다.
        throw const AuthException(
          'Sign in was successful, '
          'but user information could not be retrieved. (User is null)',
        );
      }
      return user;
    } on AuthException catch (e) {
      // Supabase에서 발생한 AuthException (예: 잘못된 이메일/비밀번호)을
      // 그대로 다시 throw. Repository 계층에서 Failure로 변환.
      throw AuthenticationException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      // 기타 예상치 못한 에러 처리
      throw UnknownException(
        message: 'An unexpected error occurred while login: ${e.toString()}',
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _supabaseClient.auth.signOut();
    } on AuthException catch (e) {
      throw AuthenticationException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(
        message:
            'An unexpected error occurred while logging out: ${e.toString()}',
      );
    }
  }
}
